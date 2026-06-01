declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $inputList:=$root/ПачкаВходящихДокументов/ВХОДЯЩАЯ_ОПИСЬ;
declare variable $fileTitle:=$root/ЗаголовокФайла;
declare variable $packNum:=$inputList/НомерПачки;
declare variable $fName:=$root/ИмяФайла;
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
declare function local:ddmmyyyy-to-date($dateString as xs:string?) as xs:date?
{
if (empty($dateString)) then () else if (not(matches($dateString,'^\D*(\d{2})\D*(\d{2})\D*(\d{4})\D*$'))) then () else xs:date(replace($dateString,'^\D*(\d{2})\D*(\d{2})\D*(\d{4})\D*$','$3-$2-$1'))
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
declare function local:addMonth($date as xs:date, $month as xs:integer) as xs:date
{
$date + xs:yearMonthDuration('P1M') * $month
};
declare function local:valueInSequence($value as xs:anyAtomicType?, $seq as xs:anyAtomicType*) as xs:boolean
{
$value = $seq
};
declare function local:repeat-string($stringToRepeat as xs:string?, $count as xs:integer) as xs:string
{
string-join((for $i in 1 to $count return $stringToRepeat),'')
};
declare function local:pad-integer-to-length($integerToPad as xs:anyAtomicType?, $length as xs:integer) as xs:string
{
concat (local:repeat-string( '0',$length - string-length(string($integerToPad))), string($integerToPad))
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
<БлокПроверок ID="ВСЗЛ.ВнешН.1" name="Блок проверок Номер пачки внешний">
<Проверка ID="1">
<Описание>Значения элементов блока 'Номер пачки внешний' должны соответствовать имени файла данных</Описание>
<РезультатЗапроса>
{
local:getResult(if (not(local:notExistsOrEmpty($packNum/Основной))) then if (contains($fName, concat('DCK-',local:pad-integer-to-length(data($packNum/Основной),5),'-'))) then () else local:nodePosition($packNum/Основной) else if (not(local:notExistsOrEmpty($packNum/ПоПодразделению))) then if (contains($fName, concat('DCK-',local:pad-integer-to-length(data($packNum/ПоПодразделению),5),'.'))) then () else local:nodePosition($packNum/ПоПодразделению) else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>При значении 'ПОРТАЛ ГОСУСЛУГ' или 'АГЕНТ ПОРТАЛА ПФР' элемента 'Источник данных' блока 'Заголовок файла' должен быть указан элемент 'Основной', элемент 'По подразделению' должен отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(if (local:valueInSequence($fileTitle/ИсточникДанных, ('ПОРТАЛ ГОСУСЛУГ', 'АГЕНТ ПОРТАЛА ПФР'))) then if (not(local:notExistsOrEmpty($packNum/Основной)) and local:notExistsOrEmpty($packNum/ПоПодразделению)) then () else local:nodePosition($packNum) else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
