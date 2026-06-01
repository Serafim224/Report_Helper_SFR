declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $inputList:=$root/ПачкаВходящихДокументов/ВХОДЯЩАЯ_ОПИСЬ;
declare variable $query:=$root/ПачкаВходящихДокументов/ЗАПРОС_УТОЧНЕНИЯ_ЗАПОЛНЕННЫЙ;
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
declare function local:ddmmyyyy-to-date($dateString as xs:string?) as xs:date?
{
if (empty($dateString)) then () else if (not(matches($dateString,'^\D*(\d{2})\D*(\d{2})\D*(\d{4})\D*$'))) then () else xs:date(replace($dateString,'^\D*(\d{2})\D*(\d{2})\D*(\d{4})\D*$','$3-$2-$1'))
};
declare function local:valueInSequence($value as xs:anyAtomicType?, $seq as xs:anyAtomicType*) as xs:boolean
{
$value = $seq
};
declare function local:getQuarterByMonth($month as xs:integer) as xs:integer
{
if ($month = (1,2,3)) then 1 else if ($month = (4,5,6)) then 2 else if ($month = (7,8,9)) then 3 else if ($month = (10,11,12)) then 4 else local:result('0','','','')
};
declare function local:needCheckAddTariffBlock($node as node(), $month as xs:integer) as xs:boolean
{
let $sumStg := sum( for $stg in $node let $isDD := (count($stg/ЛьготныйСтаж[local:valueInSequence(ОсобенностиУчета/ДекретДети, ('ВРНЕТРУД', 'ДЕКРЕТ', 'ДЛОТПУСК'))]) > 0) let $isOUT := (count($stg/ЛьготныйСтаж[ОсобенностиУчета/ОсобыеУсловияТруда/ОснованиеОУТ = '27-1']) > 0) let $isV := (count($stg/ЛьготныйСтаж[local:valueInSequence(ОсобенностиУчета/ВыслугаЛет/ОснованиеВЛ, ('27-11ГР', '27-11ВП', '27-14'))]) > 0) where local:valueInSequence($month, local:monthSequenceFromPeriod(local:ddmmyyyy-to-date($stg/ДатаНачалаПериода), local:ddmmyyyy-to-date($stg/ДатаКонцаПериода))) return if ($isDD or ($isOUT and $isV)) then 1 else local:result('0','','','') ) return if ($sumStg > 0) then false() else true()
};
declare function local:isEmpty($element) as xs:boolean
{
local:all-whitespace(string($element))
};
declare function local:notExistsOrEmpty($element) as xs:boolean
{
not(exists($element)) or local:isEmpty($element)
};
declare function local:numberNaN($val) as xs:double
{
let $result := if (not(exists($val)) or $val='') then local:result('0','','','') else number($val) return $result
};
declare function local:monthSequenceFromPeriod($dateFrom as xs:date, $dateTo as xs:date) as xs:anyAtomicType*
{
let $rv := () for $i in (month-from-date($dateFrom) to month-from-date($dateTo)) return insert-before($rv,1,$i)
};
declare function local:dictQuarterSequence($quarter as xs:integer) as xs:anyAtomicType*
{
if ($quarter = 1) then (1,2,3) else if ($quarter = 2) then (4,5,6) else if ($quarter = 3) then (7,8,9) else if ($quarter = 4) then (10,11,12) else (0,0,0)
};
declare function local:addYear($date as xs:date, $year as xs:integer) as xs:date
{
$date + xs:yearMonthDuration('P1Y') * $year
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
<БлокПроверок ID="ВСЗЛ.ЗУС.1" name="Блок проверок Запрос об уточнении сведений (заполненный)">
<Проверка ID="1">
<Описание>'Место рождения' должно быть указано</Описание>
<РезультатЗапроса>
{
local:getResult(for $q in $query return if (not(local:notExistsOrEmpty($q/МестоРождения))) then () else local:nodePosition($q))}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>При значении 'прежде' элемента 'Отметка о прежней регистрации' должен присутствовать блок 'Прежняя регистрация'; при значении 'никогда' - должен отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(for $q in $query return if ($q/ОтметкаОпрежнейРегистрации = 'ПРЕЖДЕ') then if (not(local:notExistsOrEmpty($q/ПрежняяРегистрация))) then () else local:nodePosition($q) else if (local:notExistsOrEmpty($q/ПрежняяРегистрация)) then () else local:nodePosition($q/ПрежняяРегистрация))}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>'Дата заполнения' не должна превышать 'Дату составления' пачки документов, указанную в блоке 'Входящая опись'</Описание>
<РезультатЗапроса>
{
local:getResult(for $q in $query return if (local:ddmmyyyy-to-date($q/ДатаЗаполнения) <= local:ddmmyyyy-to-date($inputList/ДатаСоставления)) then () else local:nodePosition($q/ДатаЗаполнения))}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>'Дата заполнения' должна быть больше либо равна 'Даты выдачи' блока 'Документ' блока 'Удостоверяющий документ'</Описание>
<РезультатЗапроса>
{
local:getResult(for $q in $query return if (local:ddmmyyyy-to-date($q/ДатаЗаполнения) >= local:ddmmyyyy-to-date($q/УдостоверяющийДокумент/Документ/ДатаВыдачи)) then () else local:nodePosition($q/ДатаЗаполнения))}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
