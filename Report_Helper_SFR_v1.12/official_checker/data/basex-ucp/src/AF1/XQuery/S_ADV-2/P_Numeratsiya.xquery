declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $numeration:=$root//Квартира;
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
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
<БлокПроверок ID="ВСЗЛ.Нум.1" name="Проверки унифицированного блока 'Нумерация'">
<Проверка ID="1">
<Описание>Сокращение должно быть указано</Описание>
<РезультатЗапроса>
{
let $numeration:=$root//Дом
return local:getResult(
					if (count($numeration) > 0) then 
						for $n in $numeration 
							return if (not(local:notExistsOrEmpty($n/Сокращение))) then () 
							else local:nodePosition($n) else ()
				)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Номер должен быть указан</Описание>
<РезультатЗапроса>
{
let $numeration:=$root//Дом
return local:getResult(
					if (count($numeration) > 0) then 
						for $n in $numeration 
							return if (not(local:notExistsOrEmpty($n/Номер))) then () 
							else local:nodePosition($n) else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="1">
<Описание>Сокращение должно быть указано</Описание>
<РезультатЗапроса>
{
let $numeration:=$root//Корпус
return local:getResult(
					if (count($numeration) > 0) then 
						for $n in $numeration 
							return if (not(local:notExistsOrEmpty($n/Сокращение))) then () 
							else local:nodePosition($n) else ()
				)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Номер должен быть указан</Описание>
<РезультатЗапроса>
{
let $numeration:=$root//Корпус
return local:getResult(
					if (count($numeration) > 0) then 
						for $n in $numeration 
							return if (not(local:notExistsOrEmpty($n/Номер))) then () 
							else local:nodePosition($n) else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="1">
<Описание>Сокращение должно быть указано</Описание>
<РезультатЗапроса>
{
let $numeration:=$root//Квартира
return local:getResult(
					if (count($numeration) > 0) then 
						for $n in $numeration 
							return if (not(local:notExistsOrEmpty($n/Сокращение))) then () 
							else local:nodePosition($n) else ()
				)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Номер должен быть указан</Описание>
<РезультатЗапроса>
{
let $numeration:=$root//Квартира
return local:getResult(
					if (count($numeration) > 0) then 
						for $n in $numeration 
							return if (not(local:notExistsOrEmpty($n/Номер))) then () 
							else local:nodePosition($n) else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
