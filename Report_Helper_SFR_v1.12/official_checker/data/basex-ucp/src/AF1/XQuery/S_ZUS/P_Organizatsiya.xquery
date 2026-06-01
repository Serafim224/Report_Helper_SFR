declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $fName:=$root/ИмяФайла;
declare variable $org:=$root/ПачкаВходящихДокументов/ЗАПРОС_УТОЧНЕНИЯ_ЗАПОЛНЕННЫЙ/ПрежняяРегистрация/АнкетуПринял;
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
declare function local:notExistsOrEmpty($element) as xs:boolean
{
not(exists($element)) or local:isEmpty($element)
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
<БлокПроверок ID="ВСЗЛ.ОРГ.1" name="Организация">
<Проверка ID="1">
<Описание>Элементы 'Код по ЕГРИП', 'Код по ЕГРЮЛ' не могут быть указаны одновременно</Описание>
<РезультатЗапроса>
{
let $fileTitle:=$root/ЗаголовокФайла
let $org:=$root/ПачкаВходящихДокументов/ЗАПРОС_УТОЧНЕНИЯ_ЗАПОЛНЕННЫЙ/ПрежняяРегистрация/АнкетуПередал
let $fName:=$root/ИмяФайла
return local:getResult(for $o in $org return if (not(local:notExistsOrEmpty($o/КодЕГРИП)) and not(local:notExistsOrEmpty($o/КодЕГРЮЛ))) then local:nodePosition($o) else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Значение элемента 'Регистрационный номер' должно соответствовать имени файла данных</Описание>
<РезультатЗапроса>
{
let $fileTitle:=$root/ЗаголовокФайла
let $org:=$root/ПачкаВходящихДокументов/ЗАПРОС_УТОЧНЕНИЯ_ЗАПОЛНЕННЫЙ/ПрежняяРегистрация/АнкетуПередал
let $fName:=$root/ИмяФайла
return local:getResult(for $o in $org return if (not(local:notExistsOrEmpty($o/РегистрационныйНомер))) then if (contains($fName, $o/РегистрационныйНомер)) then () else local:nodePosition($o) else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>Блок 'Налоговый номер' должен быть указан. Исключение: при значении ПОРТАЛ ГОСУСЛУГ элемента 'Источник данных' блока 'Заголовок файла' блок 'Налоговый номер' необязателен для заполнения</Описание>
<РезультатЗапроса>
{
let $fileTitle:=$root/ЗаголовокФайла
let $org:=$root/ПачкаВходящихДокументов/ЗАПРОС_УТОЧНЕНИЯ_ЗАПОЛНЕННЫЙ/ПрежняяРегистрация/АнкетуПередал
let $fName:=$root/ИмяФайла
return local:getResult(for $o in $org return if ($fileTitle/ИсточникДанных != 'ПОРТАЛ ГОСУСЛУГ') then if (not(local:notExistsOrEmpty($o/НалоговыйНомер))) then () else local:nodePosition($o) else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>Элемент Наименование организации должен быть указан</Описание>
<РезультатЗапроса>
{
let $fileTitle:=$root/ЗаголовокФайла
let $org:=$root/ПачкаВходящихДокументов/ЗАПРОС_УТОЧНЕНИЯ_ЗАПОЛНЕННЫЙ/ПрежняяРегистрация/АнкетуПередал
let $fName:=$root/ИмяФайла
return local:getResult(for $o in $org return if (not(local:notExistsOrEmpty($o/НаименованиеОрганизации))) then () else local:nodePosition($o))}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>Элемент Наименование организации краткое должен быть указан</Описание>
<РезультатЗапроса>
{
let $fileTitle:=$root/ЗаголовокФайла
let $org:=$root/ПачкаВходящихДокументов/ЗАПРОС_УТОЧНЕНИЯ_ЗАПОЛНЕННЫЙ/ПрежняяРегистрация/АнкетуПередал
let $fName:=$root/ИмяФайла
return local:getResult(for $o in $org return if (not(local:notExistsOrEmpty($o/НаименованиеКраткое))) then () else local:nodePosition($o))}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>Элемент Регистрационный номер должен быть указан</Описание>
<РезультатЗапроса>
{
let $fileTitle:=$root/ЗаголовокФайла
let $org:=$root/ПачкаВходящихДокументов/ЗАПРОС_УТОЧНЕНИЯ_ЗАПОЛНЕННЫЙ/ПрежняяРегистрация/АнкетуПередал
let $fName:=$root/ИмяФайла
return local:getResult(for $o in $org return if (not(local:notExistsOrEmpty($o/РегистрационныйНомер))) then () else local:nodePosition($o))}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="7">
<Описание>Если блок 'Подразделение' указан, то должен быть заполнен хотя бы один из элементов 'Номер подразделения организации' или 'Наименование подразделения организации'</Описание>
<РезультатЗапроса>
{
let $fileTitle:=$root/ЗаголовокФайла
let $org:=$root/ПачкаВходящихДокументов/ЗАПРОС_УТОЧНЕНИЯ_ЗАПОЛНЕННЫЙ/ПрежняяРегистрация/АнкетуПередал
let $fName:=$root/ИмяФайла
return local:getResult(for $o in $org return if (exists($o/Подразделение)) then if (not(local:notExistsOrEmpty($o/Подразделение/НаименованиеПодразделения)) or not(local:notExistsOrEmpty($o/Подразделение/НомерПодразделения))) then () else local:nodePosition($o/Подразделение) else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="1">
<Описание>Элементы 'Код по ЕГРИП', 'Код по ЕГРЮЛ' не могут быть указаны одновременно</Описание>
<РезультатЗапроса>
{
let $fileTitle:=$root/ЗаголовокФайла
let $org:=$root/ПачкаВходящихДокументов/ЗАПРОС_УТОЧНЕНИЯ_ЗАПОЛНЕННЫЙ/ПрежняяРегистрация/АнкетуПринял
let $fName:=$root/ИмяФайла
return local:getResult(for $o in $org return if (not(local:notExistsOrEmpty($o/КодЕГРИП)) and not(local:notExistsOrEmpty($o/КодЕГРЮЛ))) then local:nodePosition($o) else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Значение элемента 'Регистрационный номер' должно соответствовать имени файла данных</Описание>
<РезультатЗапроса>
{
let $fileTitle:=$root/ЗаголовокФайла
let $org:=$root/ПачкаВходящихДокументов/ЗАПРОС_УТОЧНЕНИЯ_ЗАПОЛНЕННЫЙ/ПрежняяРегистрация/АнкетуПринял
let $fName:=$root/ИмяФайла
return local:getResult(for $o in $org return if (not(local:notExistsOrEmpty($o/РегистрационныйНомер))) then if (contains($fName, $o/РегистрационныйНомер)) then () else local:nodePosition($o) else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>Блок 'Налоговый номер' должен быть указан. Исключение: при значении ПОРТАЛ ГОСУСЛУГ элемента 'Источник данных' блока 'Заголовок файла' блок 'Налоговый номер' необязателен для заполнения</Описание>
<РезультатЗапроса>
{
let $fileTitle:=$root/ЗаголовокФайла
let $org:=$root/ПачкаВходящихДокументов/ЗАПРОС_УТОЧНЕНИЯ_ЗАПОЛНЕННЫЙ/ПрежняяРегистрация/АнкетуПринял
let $fName:=$root/ИмяФайла
return local:getResult(for $o in $org return if ($fileTitle/ИсточникДанных != 'ПОРТАЛ ГОСУСЛУГ') then if (not(local:notExistsOrEmpty($o/НалоговыйНомер))) then () else local:nodePosition($o) else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>Элемент Наименование организации должен быть указан</Описание>
<РезультатЗапроса>
{
let $fileTitle:=$root/ЗаголовокФайла
let $org:=$root/ПачкаВходящихДокументов/ЗАПРОС_УТОЧНЕНИЯ_ЗАПОЛНЕННЫЙ/ПрежняяРегистрация/АнкетуПринял
let $fName:=$root/ИмяФайла
return local:getResult(for $o in $org return if (not(local:notExistsOrEmpty($o/НаименованиеОрганизации))) then () else local:nodePosition($o))}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>Элемент Наименование организации краткое должен быть указан</Описание>
<РезультатЗапроса>
{
let $fileTitle:=$root/ЗаголовокФайла
let $org:=$root/ПачкаВходящихДокументов/ЗАПРОС_УТОЧНЕНИЯ_ЗАПОЛНЕННЫЙ/ПрежняяРегистрация/АнкетуПринял
let $fName:=$root/ИмяФайла
return local:getResult(for $o in $org return if (not(local:notExistsOrEmpty($o/НаименованиеКраткое))) then () else local:nodePosition($o))}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>Элемент Регистрационный номер должен быть указан</Описание>
<РезультатЗапроса>
{
let $fileTitle:=$root/ЗаголовокФайла
let $org:=$root/ПачкаВходящихДокументов/ЗАПРОС_УТОЧНЕНИЯ_ЗАПОЛНЕННЫЙ/ПрежняяРегистрация/АнкетуПринял
let $fName:=$root/ИмяФайла
return local:getResult(for $o in $org return if (not(local:notExistsOrEmpty($o/РегистрационныйНомер))) then () else local:nodePosition($o))}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="7">
<Описание>Если блок 'Подразделение' указан, то должен быть заполнен хотя бы один из элементов 'Номер подразделения организации' или 'Наименование подразделения организации'</Описание>
<РезультатЗапроса>
{
let $fileTitle:=$root/ЗаголовокФайла
let $org:=$root/ПачкаВходящихДокументов/ЗАПРОС_УТОЧНЕНИЯ_ЗАПОЛНЕННЫЙ/ПрежняяРегистрация/АнкетуПринял
let $fName:=$root/ИмяФайла
return local:getResult(for $o in $org return if (exists($o/Подразделение)) then if (not(local:notExistsOrEmpty($o/Подразделение/НаименованиеПодразделения)) or not(local:notExistsOrEmpty($o/Подразделение/НомерПодразделения))) then () else local:nodePosition($o/Подразделение) else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
