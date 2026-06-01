declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $fileTitle:=$root/ЗаголовокФайла;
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
declare function local:mergeBooleanValues($sequence) as xs:boolean
{
if (count($sequence) = 1) then $sequence[1] else ($sequence[1] and local:mergeBooleanValues($sequence[position() > 1]))
};
declare function local:notEmptyElementsInSequence($parent, $sequence) as xs:boolean*
{
let $rv := () return if (count($sequence) = 0) then for $elem in $parent/child::* return insert-before($rv, 1, if (exists($elem)) then if (count($elem/child::*) > 0) then true() else not(local:isEmpty($elem)) else false()) else for $item in $sequence let $node := $parent/child::*[local-name(.) = $item] return insert-before($rv, 1, if (exists($node)) then if (count($node/child::*) > 0) then true() else not(local:isEmpty($node)) else false())
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
<БлокПроверок ID="ВОДП.ПРОГ.1" name="Блок проверок унифицированного блока 'Программа подготовки данных'">
<Проверка ID="2">
<Описание>Элемент Версия должен быть заполнен</Описание>
<РезультатЗапроса>
{
local:getResult(if (local:mergeBooleanValues(local:notEmptyElementsInSequence($fileTitle/ПрограммаПодготовкиДанных, ('Версия')))) then () else local:nodePosition($fileTitle/ПрограммаПодготовкиДанных))}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
</БлокПроверок>
