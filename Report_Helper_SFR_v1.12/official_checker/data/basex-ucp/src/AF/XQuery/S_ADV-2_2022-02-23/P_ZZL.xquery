declare default element namespace 'http://пф.рф/АДВ-2/2022-02-23';
declare namespace УТ = "http://пф.рф/УТ/2022-07-14";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare variable $anketa:=$root/АДВ-2;
declare variable $idCard:=$root/АДВ-2/УдостоверяющийДокумент;
declare variable $fillDate:=$anketa/ДатаЗаполнения;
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
declare function local:chars($arg as xs:string?) as xs:string*
{

				for $ch in string-to-codepoints($arg)
				return codepoints-to-string($ch)
			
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
declare function local:repeat-string($stringToRepeat as xs:string?, $count as xs:integer) as xs:string
{
string-join((for $i in 1 to $count return $stringToRepeat),'')
};
declare function local:pad-integer-to-length($integerToPad as xs:anyAtomicType?, $length as xs:integer) as xs:string
{

				concat
					(local:repeat-string(
					'0',$length - string-length(string($integerToPad))),
					string($integerToPad))
			
};
declare function local:getDateFromSpecial($specialDate) as xs:date
{

				let $d := if (not(local:notExistsOrEmpty($specialDate/УТ:День)) and $specialDate/УТ:День != '0') then local:pad-integer-to-length($specialDate/УТ:День,2) else '01'
				let $m := if (not(local:notExistsOrEmpty($specialDate/УТ:Месяц)) and $specialDate/УТ:Месяц != '0') then local:pad-integer-to-length($specialDate/УТ:Месяц,2) else '01'
				let $y := $specialDate/УТ:Год
				return xs:date(concat($y,'-',$m,'-',$d))
			
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
<БлокПроверок ID="ВСЗЛ.ЗЗЛ.1" name="Блок логических правил проверки, применяемых к любому виду заявлений (уведомлений) застрахованного лица">
<Проверка ID="2">
<Описание>Дата заполнения должна быть меньше или равна текущей дате</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $limitDate := xs:date(current-dateTime() + xs:dayTimeDuration('PT9H'))
					return if ($fillDate <= $limitDate) then ()
					else local:result(local:nodePosition($fillDate),'','','')
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="7">
<Описание>Дата выдачи документа удостоверяющего личность заявителя не должна быть позже даты заполнения заявления</Описание>
<РезультатЗапроса>
{

(: require "$idCard" :)
(: require "$fillDate" :)
local:getResult(
  for $e in $idCard
  let $date := $idCard/УТ:ДатаВыдачи
  let $message :=
    string-join((
      'Дата выдачи документа, удостоверяющего личность заявителя =',
      $date,
      'не должна быть позже даты заполнения заявления =',
      $fillDate), ' ')
  where
    $date > $fillDate
  return
    local:result(local:nodePosition($e), $message, '', '')
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>

