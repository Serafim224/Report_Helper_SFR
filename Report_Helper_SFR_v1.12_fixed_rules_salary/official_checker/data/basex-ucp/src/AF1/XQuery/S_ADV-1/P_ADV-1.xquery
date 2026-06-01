declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $fileTitle:=$root/ЗаголовокФайла;
declare variable $inputList:=$root/ПачкаВходящихДокументов/ВХОДЯЩАЯ_ОПИСЬ;
declare variable $anketa:=$root/ПачкаВходящихДокументов/АНКЕТА_ЗЛ;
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
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
declare function local:isEmpty($element) as xs:boolean
{
local:all-whitespace(string($element))
};
declare function local:notExistsOrEmpty($element) as xs:boolean
{

				not(exists($element)) or local:isEmpty($element)
			
};
<БлокПроверок ID="ВСЗЛ.АДВ-1.1" name="Блок проверок АДВ-1">
<Проверка ID="2">
<Описание>'Дата заполнения' должна быть больше или равна 'Даты рождения' блока 'Анкетные данные'</Описание>
<РезультатЗапроса>
{
local:getResult(if (count($anketa[exists(АнкетныеДанные/ДатаРождения)]) > 0) then for $a in $anketa[exists(АнкетныеДанные/ДатаРождения)] let $fillDate := $a/ДатаЗаполнения let $dateBirth := $a/АнкетныеДанные/ДатаРождения return if (local:ddmmyyyy-to-date($fillDate) >= local:ddmmyyyy-to-date($dateBirth)) then () else local:nodePosition($fillDate) else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>Должен быть заполнен хотя бы один из блоков 'Адрес регистрации' и 'Адрес фактический' блока 'Анкетные данные'</Описание>
<РезультатЗапроса>
{
local:getResult(for $a in $anketa let $regAddress := $a/АнкетныеДанные/АдресРегистрации let $factAddress := $a/АнкетныеДанные/АдресФактический return if (not(exists($regAddress)) and not(exists($factAddress))) then local:nodePosition($a) else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>Должен быть заполнен хотя бы один из блоков 'Адрес регистрации' и 'Адрес фактический' блока 'Анкетные данные' при значении 'ОРГАН_ЗАГС' элемента 'Источник данных' блока 'Заголовок файла'</Описание>
<РезультатЗапроса>
{
local:getResult(for $a in $anketa return if ($fileTitle/ИсточникДанных = 'ОРГАН_ЗАГС') then let $regAddress := $a/АнкетныеДанные/АдресРегистрации let $factAddress := $a/АнкетныеДанные/АдресФактический return if (not(exists($regAddress)) and not(exists($factAddress))) then local:nodePosition($a) else () else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
</БлокПроверок>
