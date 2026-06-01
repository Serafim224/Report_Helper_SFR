declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $inputList:=$root/ПачкаВходящихДокументов/ВХОДЯЩАЯ_ОПИСЬ;
declare variable $anketa:=$root/ПачкаВходящихДокументов/ЗАЯВЛЕНИЕ_О_ДУБЛИКАТЕ;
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
declare function local:isEmpty($element) as xs:boolean
{
local:all-whitespace(string($element))
};
declare function local:notExistsOrEmpty($element) as xs:boolean
{
not(exists($element)) or local:isEmpty($element)
};
declare function local:addYear($date as xs:date, $year as xs:integer) as xs:date
{
$date + xs:yearMonthDuration('P1Y') * $year
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
declare function local:getFIO($fio) as xs:string
{

				concat($fio/Фамилия, ' ', $fio/Имя, if (local:isEmpty($fio/Отчество)) then '' else concat(' ', $fio/Отчество))
			
};
<БлокПроверок ID="ВСЗЛ.АДВ-3.1" name="Блок проверок АДВ-3">
<Проверка ID="1">
<Описание>'Место рождения из страхового свидетельства' должно быть указано</Описание>
<РезультатЗапроса>
{
local:getResult(for $a in $anketa return if (not(local:notExistsOrEmpty($a/МестоРожденияИзСтрахового))) then () else 
					local:result(local:nodePosition($a),'','СНИЛС, ФИО',concat($a/СтраховойНомер, ', ', local:getFIO($a/ФИОизСтрахового)))
					)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>Если указана 'Отметка о представлении сведений', то 'Страховой номер' должен быть указан</Описание>
<РезультатЗапроса>
{
local:getResult(for $a in $anketa return if (not(local:notExistsOrEmpty($a/ОтметкаОпредставленииСведений))) then if (local:notExistsOrEmpty($a/СтраховойНомер)) then 
					local:result(local:nodePosition($a/ОтметкаОпредставленииСведений),'','СНИЛС, ФИО',concat($a/СтраховойНомер, ', ', local:getFIO($a/ФИОизСтрахового)))
					else () else ())}
</РезультатЗапроса>
<КодРезультата>10</КодРезультата>
</Проверка>
<Проверка ID="11">
<Описание>Реквизиты и элементы ФИО, Пол, Дата рождения, Место рождения блока Изменившиеся данные не заполняются</Описание>
<РезультатЗапроса>
{
local:getResult(for $a in $anketa return if (exists($a/ИзменившиесяДанные)) then let $child := ('ФИО', 'Пол', 'ДатаРождения', 'ДатаРожденияОсобая', 'МестоРождения') for $c in $a/ИзменившиесяДанные/child::* return if (local-name($c) = $child) then 
					local:result(local:nodePosition($c),'','СНИЛС, ФИО',concat($a/СтраховойНомер, ', ', local:getFIO($a/ФИОизСтрахового)))
					else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
