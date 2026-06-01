declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $inputList:=$root/ПачкаВходящихДокументов/ВХОДЯЩАЯ_ОПИСЬ;
declare variable $anketa:=$root/ПачкаВходящихДокументов/ЗАЯВЛЕНИЕ_ОБ_ОБМЕНЕ;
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
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
declare function local:getFIO($fio) as xs:string
{

				concat($fio/Фамилия, ' ', $fio/Имя, if (local:isEmpty($fio/Отчество)) then '' else concat(' ', $fio/Отчество))
			
};
<БлокПроверок ID="ВСЗЛ.АДВ-2.1" name="Блок проверок АДВ-2">
<Проверка ID="1">
<Описание>'Дата заполнения' не должна превышать 'Дату составления' пачки документов, указанную в блоке 'Входящая опись'</Описание>
<РезультатЗапроса>
{
local:getResult(let $listDate := $inputList/ДатаСоставления for $a in $anketa let $fillDate := $a/ДатаЗаполнения return if (local:ddmmyyyy-to-date($fillDate) <= local:ddmmyyyy-to-date($listDate)) then () else 
					local:result(local:nodePosition($fillDate),'','СНИЛС, ФИО',concat($a/СтраховойНомер, ', ', local:getFIO($a/ФИОизСтрахового)))
					)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Должен быть указан хотя бы один из следующих элементов или блоков 'Изменившиеся данные', 'Признак отмены фамилии', 'Признак отмены имени', 'Признак отмены отчества' и 'Признак отмены места рождения'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $a in $anketa 
						return if (
								local:notExistsOrEmpty($a/ИзменившиесяДанные) 
							and local:notExistsOrEmpty($a/ПризнакОтменыФамилии)
							and local:notExistsOrEmpty($a/ПризнакОтменыИмени)
							and local:notExistsOrEmpty($a/ПризнакОтменыОтчества) 
							and local:notExistsOrEmpty($a/ПризнакОтменыМестаРождения)
							) then local:result(local:nodePosition($a),'','СНИЛС, ФИО',concat($a/СтраховойНомер, ', ', local:getFIO($a/ФИОизСтрахового)))
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>'Дата заполнения' должна быть больше либо равна 'Даты выдачи' блока 'Документ' блока 'Удостоверяющий документ'</Описание>
<РезультатЗапроса>
{
local:getResult(for $a in $anketa let $fillDate := $a/ДатаЗаполнения let $dateGiven := $a/УдостоверяющийДокумент/Документ/ДатаВыдачи return if (local:ddmmyyyy-to-date($fillDate) >= local:ddmmyyyy-to-date($dateGiven)) then () else 
					local:result(local:nodePosition($fillDate),'','СНИЛС, ФИО',concat($a/СтраховойНомер, ', ', local:getFIO($a/ФИОизСтрахового)))
					)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="7">
<Описание>Элементы блока 'ФИО' блока 'Изменившиеся данные' не должны совпадать с одноименными элементами ФИО из страхового свидетельства</Описание>
<РезультатЗапроса>
{
local:getResult(for $a in $anketa return if ( $a/ИзменившиесяДанные/ФИО/Фамилия = $a/ФИОизСтрахового/Фамилия and $a/ИзменившиесяДанные/ФИО/Имя = $a/ФИОизСтрахового/Имя and ( (local:notExistsOrEmpty($a/ИзменившиесяДанные/ФИО/Отчество) and local:notExistsOrEmpty($a/ФИОизСтрахового/Отчество)) or (not(local:notExistsOrEmpty($a/ИзменившиесяДанные/ФИО/Отчество)) and not(local:notExistsOrEmpty($a/ФИОизСтрахового/Отчество)) and $a/ИзменившиесяДанные/ФИО/Отчество = $a/ФИОизСтрахового/Отчество) ) ) then 
					local:result(local:nodePosition($a/ИзменившиесяДанные/ФИО),'','СНИЛС, ФИО',concat($a/СтраховойНомер, ', ', local:getFIO($a/ФИОизСтрахового)))
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="8">
<Описание>Если 'Признак отмены отчества' принимает значение 'ОТМЕНЕНО', то элемент 'Отчество' блока 'ФИО' блока 'Изменившиеся данные' должен быть пустой</Описание>
<РезультатЗапроса>
{
local:getResult(for $a in $anketa return if (not(local:notExistsOrEmpty($a/ПризнакОтменыОтчества)) and $a/ПризнакОтменыОтчества = 'ОТМЕНЕНО') then if (local:notExistsOrEmpty($a/ИзменившиесяДанные/ФИО/Отчество)) then () else
					local:result(local:nodePosition($a/ИзменившиесяДанные/ФИО/Отчество),'','СНИЛС, ФИО',concat($a/СтраховойНомер, ', ', local:getFIO($a/ФИОизСтрахового)))
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="9">
<Описание>Если 'Признак отмены места рождения' принимает значение 'ОТМЕНЕНО', то блок 'Место рождения' блока 'Изменившиеся данные' должен отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(for $a in $anketa return if (not(local:notExistsOrEmpty($a/ПризнакОтменыМестаРождения)) and $a/ПризнакОтменыМестаРождения = 'ОТМЕНЕНО') then if (local:notExistsOrEmpty($a/ИзменившиесяДанные/МестоРождения)) then () else
					local:result(local:nodePosition($a/ИзменившиесяДанные/МестоРождения),'','СНИЛС, ФИО',concat($a/СтраховойНомер, ', ', local:getFIO($a/ФИОизСтрахового)))
					else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="10">
<Описание>Должен присутствовать хотя бы один из элементов и блоков 'ФИО', 'Пол', 'Дата рождения', 'Место рождения', 'Адрес регистрации' и 'Адрес фактический' блока 'Изменившиеся данные'</Описание>
<РезультатЗапроса>
{

					local:getResult(
					if (count($anketa[exists(ИзменившиесяДанные)]) > 0) then 
						for $a in $anketa[exists(ИзменившиесяДанные)] 
						return if (
								local:notExistsOrEmpty($a/ИзменившиесяДанные/ФИО) 
							and local:notExistsOrEmpty($a/ИзменившиесяДанные/Пол) 
							and local:notExistsOrEmpty($a/ИзменившиесяДанные/ДатаРождения)
							and local:notExistsOrEmpty($a/ИзменившиесяДанные/ДатаРожденияОсобая)
							and local:notExistsOrEmpty($a/ИзменившиесяДанные/МестоРождения) 
							and local:notExistsOrEmpty($a/ИзменившиесяДанные/АдресРегистрации) 
							and local:notExistsOrEmpty($a/ИзменившиесяДанные/АдресФактический)) 
							then local:result(local:nodePosition($a/ИзменившиесяДанные),'','СНИЛС, ФИО',concat($a/СтраховойНомер, ', ', local:getFIO($a/ФИОизСтрахового)))
						else () 
					else ())
				}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="11">
<Описание>Если в составе блока Изменившиеся данные указан блок 'ФИО', то должен быть заполнен хотя бы один из элементов Фамилия, Имя, Отчество этого блока</Описание>
<РезультатЗапроса>
{
local:getResult(for $a in $anketa return if (exists($a/ИзменившиесяДанные/ФИО)) then if (local:notExistsOrEmpty($a/ИзменившиесяДанные/ФИО/Фамилия) and local:notExistsOrEmpty($a/ИзменившиесяДанные/ФИО/Имя) and local:notExistsOrEmpty($a/ИзменившиесяДанные/ФИО/Отчество)) then 
					local:result(local:nodePosition($a/ИзменившиесяДанные/ФИО),'','СНИЛС, ФИО',concat($a/СтраховойНомер, ', ', local:getFIO($a/ФИОизСтрахового)))
					else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
