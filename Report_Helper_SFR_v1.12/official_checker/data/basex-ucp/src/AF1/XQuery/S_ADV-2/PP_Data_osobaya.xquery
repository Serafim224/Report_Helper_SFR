declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $anketa:=$root/ПачкаВходящихДокументов/ЗАЯВЛЕНИЕ_ОБ_ОБМЕНЕ;
declare variable $dateBirthSpecial:=$anketa//ИзменившиесяДанные/ДатаРожденияОсобая;
declare variable $pathToFIOContainer:='ФИОизСтрахового';
declare variable $pathToSnilsContainer:='СтраховойНомер';
declare function local:nodeIndex($nodes as node()*, $nodeToFind as node()) as xs:integer
{
for $seq in (1 to count($nodes)) return $seq[$nodes[$seq] is $nodeToFind]
};
declare function local:nodePosition($node as node()?) as node()
{

				element {xs:QName("Результат")} {
					string-join(
						for $ancestor in $node/ancestor-or-self::*
						let $sibsOfSameName := $ancestor/preceding-sibling::*[name() = name($ancestor)]
						let $followingSibling := $ancestor/following-sibling::*[name() = name($ancestor)]
						return
							concat(
								name($ancestor),
								if (count($sibsOfSameName) = 0 and count($followingSibling) = 0)
								then ''
								else concat('[', count($sibsOfSameName) + 1, ']')
					), '/')
				}
};
declare function local:replacePathWithPrefixes($path as xs:string?, $namespaces as xs:string*, $prefixes as xs:string*) as xs:string?
{
if (count($namespaces) > 0) then local:replacePathWithPrefixes( replace($path, local:escape-for-regex($namespaces[1]), if (local:all-whitespace($prefixes[1])) then '' else concat($prefixes[1], ':')), $namespaces[position() > 1], $prefixes[position() > 1]) else $path
};
declare function local:escape-for-regex($arg as xs:string?) as xs:string
{
replace($arg, '(\.|\[|\]|\\|\||\-|\^|\$|\?|\*|\+|\{|\}|\(|\))','\\$1')
};
declare function local:result($path as xs:string, $expected as xs:anyAtomicType, $objectName as xs:string, $objectValue as xs:anyAtomicType) as node()
{
if ($path = '0') then element {xs:QName("Результат")} { $path } else element {xs:QName("Результат")} { element {xs:QName("ПутьДоЭлемента")} { $path }, element {xs:QName("ОжидаемоеЗначение")} { $expected }, element {xs:QName("Объект")} { element {xs:QName("Наименование")} { $objectName }, element {xs:QName("Значение")} { $objectValue } } }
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
let $isLeapYear := (($year mod 4 = 0 and $year mod 100 != 0) or $year mod 400 = 0) return if ($month != '' and $day = '') then if ($month >= 1 and $month <= 12) then true() else false() else if ($month != '' and $day != '') then if ( $month >= 1 and $month <= 12 and ( ($month = (1,3,5,7,8,10,12) and $day >= 1 and $day <= 31) or ($month = (4,6,9,11) and $day >= 1 and $day <= 30) or ($month = 2 and ($isLeapYear and $day >= 1 and $day <= 29) or (not($isLeapYear) and $day >= 1 and $day <= 28) ) ) ) then true() else false() else true()
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
declare function local:name-test($testname as xs:string?, $names as xs:string*) as xs:boolean
{

				$testname = $names
				or
				$names = '*'
				or
				local:substring-after-if-contains($testname, ':') = (for $name in $names return substring-after($name, '*:'))
				or
				substring-before($testname, ':') = (for $name in $names[contains(., ':*')] return substring-before($name,':*'))
			
};
declare function local:getFIO($fio) as xs:string
{

				concat($fio/Фамилия, ' ', $fio/Имя, if (local:isEmpty($fio/Отчество)) then '' else concat(' ', $fio/Отчество))
			
};
declare function local:substring-before-if-contains($arg as xs:string?, $delim as xs:string) as xs:string?
{

				if (contains($arg, $delim)) then substring-before($arg, $delim)
				else $arg
			
};
declare function local:substring-after-if-contains($arg as xs:string?, $delim as xs:string) as xs:string?
{

				if (contains($arg, $delim)) then substring-after($arg, $delim)
				else $arg
			
};
declare function local:dynamic-path($parent as node(), $path as xs:string) as item()*
{

				let $nextStep := local:substring-before-if-contains($path, '/')
				let $restOfSteps := substring-after($path, '/')
				for $child in ($parent/*[local:name-test(name(), $nextStep)], $parent/@*[local:name-test(name(), substring-after($nextStep, '@'))])
				return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
				else $child
			
};
declare function local:get-path($parent as node(), $path as xs:string) as item()*
{

				let $resultPath := local:dynamic-path($parent, $path)
				return if (normalize-space(string($resultPath)) = '') then local:get-path($parent/parent::*, $path)
				else $resultPath
			
};
<БлокПроверок ID="ВСЗЛ.ОсобД.1" name="Дата особая">
<Проверка ID="1">
<Описание>При значении 'Дата рождения особая' допустимы только следующие варианты заполнения: ненулевой только Год (День и Месяц нулевые); ненулевые только Месяц и Год (День нулевой); ненулевые День, Месяц и Год. Причем указанные в элементах значения при объединении не могут давать правильной даты</Описание>
<РезультатЗапроса>
{
local:getResult(for $db in $dateBirthSpecial return if (not(local:notExistsOrEmpty($db))) then if (($db/Год != 0 and (local:notExistsOrEmpty($db/День) or $db/День = 0) and (local:notExistsOrEmpty($db/Месяц) or $db/Месяц = 0)) or ($db/Год != 0 and not(local:notExistsOrEmpty($db/Месяц)) and $db/Месяц != 0 and (local:notExistsOrEmpty($db/День) or $db/День = 0)) or ($db/Год != 0 and not(local:notExistsOrEmpty($db/День)) and $db/День != 0 and not(local:notExistsOrEmpty($db/Месяц)) and $db/Месяц != 0 and not(local:checkValidSpecialDate($db/Год, $db/Месяц, $db/День)))) then () else
					let $fio := local:get-path($db/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($db/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($db),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Значение элемента Год должно быть позже 1900 и не превышать значение текущего года</Описание>
<РезультатЗапроса>
{
local:getResult(let $limitDate := xs:date(current-dateTime() + xs:dayTimeDuration('PT9H')) for $db in $dateBirthSpecial return if (not(local:notExistsOrEmpty($db))) then if ($db/Год > 1900 and $db/Год <= year-from-date($limitDate)) then () else
					let $fio := local:get-path($db/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($db/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($db),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
