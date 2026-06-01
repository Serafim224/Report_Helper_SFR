declare default element namespace 'http://пф.рф/АДВ-2/2022-02-23';
declare namespace УТ = "http://пф.рф/УТ/2022-07-14";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare variable $anketa:=$root/АДВ-2;
declare variable $dateBirthSpecial:=$anketa/ИзменившиесяДанные/Данные/УТ:ДатаРожденияОсобая;
declare function local:nodeIndex($nodes as node()*, $nodeToFind as node()) as xs:integer
{
for $seq in (1 to count($nodes))
				return $seq[$nodes[$seq] is $nodeToFind]
};
declare function local:nodePosition($node as node()?) as node()
{
element
{ xs:QName("Результат")}
{
string-join(
   for $ancestor in $node/ancestor-or-self::*
       let $sibsOfSameName := $ancestor/preceding-sibling::*[name() = name($ancestor)]
       let $followingSibling := $ancestor/following-sibling::*[name() = name($ancestor)]
       return concat(name($ancestor),
          if (count($sibsOfSameName) = 0 and count($followingSibling) = 0) then '' else concat('[', count($sibsOfSameName) + 1, ']')
          ), '/')
}
};
declare function local:replacePathWithPrefixes($path as xs:string?, $namespaces as xs:string*, $prefixes as xs:string*) as xs:string?
{

				if (count($namespaces) > 0)
				   then local:replacePathWithPrefixes(
				   		replace($path, local:escape-for-regex($namespaces[1]), if (local:all-whitespace($prefixes[1])) then '' else concat($prefixes[1], ':')),
				          $namespaces[position() > 1],
				          $prefixes[position() > 1])
				   else $path
			
};
declare function local:escape-for-regex($arg as xs:string?) as xs:string
{

				replace($arg, '(\.|\[|\]|\\|\||\-|\^|\$|\?|\*|\+|\{|\}|\(|\))','\\$1')
			
};
declare function local:result($path as xs:string, $expected as xs:anyAtomicType, $objectName as xs:string, $objectValue as xs:anyAtomicType) as node()
{

				if ($path = '0') then
					element {xs:QName("Результат")}
					{
						$path
					}
				else
					element {xs:QName("Результат")}
					{
						element {xs:QName("ПутьДоЭлемента")}
						{
							$path
						},
						element {xs:QName("ОжидаемоеЗначение")}
						{
							$expected
						},
						element {xs:QName("Объект")}
						{
							element {xs:QName("Наименование")}
							{
								$objectName
							},
							element {xs:QName("Значение")}
							{
								$objectValue
							}
						}
					}
			
};
declare function local:all-whitespace($arg as xs:string?) as xs:boolean
{
normalize-space($arg) = ''
};
declare function local:isEmpty($element) as xs:boolean
{
local:all-whitespace(string($element))
};
declare function local:notExistsOrEmpty($element) as xs:boolean
{
not(exists($element)) or local:isEmpty($element)
};
declare function local:checkValidSpecialDate($year, $month, $day) as xs:boolean
{

				let $isLeapYear := (($year mod 4 = 0 and $year mod 100 != 0) or $year mod 400 = 0)
				return if ($month != '' and $day = '') then
					if ($month >= 1 and $month <= 12) then true()
					else false()
				else if ($month != '' and $day != '') then
					if (
						$month >= 1 and $month <= 12 and
						(
							($month = (1,3,5,7,8,10,12) and $day >= 1 and $day <= 31) or
							($month = (4,6,9,11) and $day >= 1 and $day <= 30) or
							($month = 2 and
								($isLeapYear and $day >= 1 and $day <= 29) or
								(not($isLeapYear) and $day >= 1 and $day <= 28)
							)
						)
					) then true()
					else false()
				else true()
			
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
<БлокПроверок ID="ВСЗЛ.ОсобД.1" name="Дата особая">
<Проверка ID="1">
<Описание>При значении 'Дата особая' допустимы только следующие варианты заполнения: ненулевой только Год (День и Месяц нулевые); ненулевые только Месяц и Год (День нулевой); ненулевые День, Месяц и Год. Причем указанные в элементах значения при объединении не могут давать правильной даты</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $limitDate := xs:date(current-dateTime() + xs:dayTimeDuration('PT9H'))					
					let $limitYear := year-from-date($limitDate)
					for $db in $dateBirthSpecial
						return if (not(local:notExistsOrEmpty($db))) then
							if (($db/УТ:Год != 0 and local:notExistsOrEmpty($db/УТ:День) and local:notExistsOrEmpty($db/УТ:Месяц)) or
								($db/УТ:Год != 0 and not(local:notExistsOrEmpty($db/УТ:Месяц)) and $db/УТ:Месяц != 0 and local:notExistsOrEmpty($db/УТ:День)) or
								($db/УТ:Год != 0 and not(local:notExistsOrEmpty($db/УТ:День)) and $db/УТ:День != 0 and not(local:notExistsOrEmpty($db/УТ:Месяц)) and $db/УТ:Месяц != 0 and
									not(local:checkValidSpecialDate($db/УТ:Год, $db/УТ:Месяц, $db/УТ:День))))
								then (for $db in $dateBirthSpecial
									return if (not(local:isEmpty($db))) then
									if ($db/УТ:Год > 1900 and $db/УТ:Год <= $limitYear)
									then ()
									else local:result(local:nodePosition($db),'','','')
									else ())
								else (local:result(local:nodePosition($db),'','',''))
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Значение элемента Год должно быть позже 1900 и не превышать значение текущего года</Описание>
<РезультатЗапроса>
{
local:getResult(())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>

