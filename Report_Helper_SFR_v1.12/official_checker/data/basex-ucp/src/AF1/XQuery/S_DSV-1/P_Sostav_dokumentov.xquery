declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $inputList:=$root/ПачкаВходящихДокументов/ВХОДЯЩАЯ_ОПИСЬ;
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
declare function local:valueInSequence($value as xs:anyAtomicType?, $seq as xs:anyAtomicType*) as xs:boolean
{
$value = $seq
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
<БлокПроверок ID="ВСЗЛ.ДОК.1" name="Блок проверок Состав документов">
<Проверка ID="1">
<Описание>При значении 'ОПИСЬ ПАЧКИ' элемента 'Тип входящей описи' значение элемента 'Количество' должно быть равно 1</Описание>
<РезультатЗапроса>
{
local:getResult(if ($inputList/ТипВходящейОписи = 'ОПИСЬ ПАЧКИ') then if (data($inputList/СоставДокументов/Количество) = 1) then () else local:nodePosition($inputList/СоставДокументов/Количество) else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Блоков 'Наличие документов' должно быть столько, сколько указано элементом 'Количество'</Описание>
<РезультатЗапроса>
{
local:getResult(if (count($inputList/СоставДокументов/НаличиеДокументов) != data($inputList/СоставДокументов/Количество)) then local:nodePosition($inputList/СоставДокументов/Количество) else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>Если 'Входящая опись. Тип входящей' описи имеет значение 'ОПИСЬ РАСПИСОК', то значение элемента 'Количество' должно быть равно либо 1, либо 2</Описание>
<РезультатЗапроса>
{
local:getResult(if ($inputList/ТипВходящейОписи = 'ОПИСЬ РАСПИСОК') then if (local:valueInSequence($inputList/СоставДокументов/Количество, (1, 2))) then () else local:nodePosition($inputList/СоставДокументов/Количество) else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>Блоки 'Наличие документов' должны быть уникальны по 'Типу документа'</Описание>
<РезультатЗапроса>
{
local:getResult(if (count($inputList/СоставДокументов/НаличиеДокументов) = count(distinct-values($inputList/СоставДокументов/НаличиеДокументов/ТипДокумента))) then () else local:nodePosition($inputList/СоставДокументов))}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>Элемент Количество должен принимать значение от 1 до 200</Описание>
<РезультатЗапроса>
{
local:getResult(for $docs in $inputList/СоставДокументов/НаличиеДокументов let $cnt := xs:integer($docs/Количество) return if ($cnt >= 1 and $cnt <= 200) then () else local:nodePosition($docs/Количество))}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>Если Входящая опись. Тип входящей описи имеет значение 'ОПИСЬ ПАЧКИ', то Тип документа может принимать одно из допустимых значений кроме 'РАСПИСКА' и 'ЗАПРОС ОБ УТОЧНЕНИИ СВЕДЕНИЙ ЗАПОЛНЕННЫЙ'</Описание>
<РезультатЗапроса>
{
local:getResult(if ($inputList/ТипВходящейОписи = 'ОПИСЬ ПАЧКИ') then for $docs in $inputList/СоставДокументов/НаличиеДокументов return if (not($docs/ТипДокумента = ('РАСПИСКА', 'АПРОС ОБ УТОЧНЕНИИ СВЕДЕНИЙ ЗАПОЛНЕННЫЙ'))) then () else local:nodePosition($docs/ТипДокумента) else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
</БлокПроверок>
