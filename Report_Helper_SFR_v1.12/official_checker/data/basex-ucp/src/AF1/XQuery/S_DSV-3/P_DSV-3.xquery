declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $inputList:=$root/ПачкаВходящихДокументов/ВХОДЯЩАЯ_ОПИСЬ_РЕЕСТРА;
declare variable $list:=$root/ПачкаВходящихДокументов/РЕЕСТР_ДСВ_РАБОТОДАТЕЛЬ;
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
declare function local:numberNaN($val) as xs:double
{
let $result := if (not(exists($val)) or $val='') then local:result('0','','','') else number($val) return $result
};
declare function local:ddmmyyyy-to-date($dateString as xs:string?) as xs:date?
{
if (empty($dateString)) then () else if (not(matches($dateString,'^\D*(\d{2})\D*(\d{2})\D*(\d{4})\D*$'))) then () else xs:date(replace($dateString,'^\D*(\d{2})\D*(\d{2})\D*(\d{4})\D*$','$3-$2-$1'))
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
declare function local:getFIO($fio) as xs:string
{

				concat($fio/Фамилия, ' ', $fio/Имя, if (local:isEmpty($fio/Отчество)) then '' else concat(' ', $fio/Отчество))
			
};
<БлокПроверок ID="ВСЗЛ.ДСВ-3.1" name="Проверки реестра лиц, за которых перечислены дополнительные страховые взносы">
<БлокПроверок ID="1" name="Блок Реестр ДСВ">
<Проверка ID="1">
<Описание>Элемент 'Количество' блока 'Наличие документов' блока 'Состав документов' должен принимать значение от 1 до 32766 и должно быть равно значению элемента 'Количество строк в реестре'</Описание>
<РезультатЗапроса>
{
local:getResult(let $cnt := $inputList/СоставДокументов/НаличиеДокументов[1]/Количество return if ($cnt >= 1 and $cnt <= 32766 and $cnt = $inputList/РеестрДСВ/КоличествоСтрок) then local:result('0','','','') else local:nodePosition($cnt))}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>При значении элемента 'Год' меньше 2011: должен быть указан хотя бы один из элементов 'Сумма перечисленных ДСВ работника' или 'Сумма перечисленных ДСВ работодателя'</Описание>
<РезультатЗапроса>
{
local:getResult(if ($inputList/РеестрДСВ/Год < 2011) then if (local:notExistsOrEmpty($inputList/РеестрДСВ/СуммаДСВРаботника) and local:notExistsOrEmpty($inputList/РеестрДСВ/СуммаДСВРаботодателя)) then local:nodePosition($inputList/РеестрДСВ) else local:result('0','','','') else local:result('0','','',''))}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>При значении элемента 'Год' больше либо равном 2011: должен быть указан только один из элементов 'Сумма перечисленных ДСВ работника' или 'Сумма перечисленных ДСВ работодателя'</Описание>
<РезультатЗапроса>
{
local:getResult(if ($inputList/РеестрДСВ/Год >= 2011) then if ( (not(local:notExistsOrEmpty($inputList/РеестрДСВ/СуммаДСВРаботника)) and (local:notExistsOrEmpty($inputList/РеестрДСВ/СуммаДСВРаботодателя) or $inputList/РеестрДСВ/СуммаДСВРаботодателя = 0)) or ((local:notExistsOrEmpty($inputList/РеестрДСВ/СуммаДСВРаботника) or $inputList/РеестрДСВ/СуммаДСВРаботника = 0) and not(local:notExistsOrEmpty($inputList/РеестрДСВ/СуммаДСВРаботодателя))) ) then local:result('0','','','') else local:nodePosition($inputList/РеестрДСВ) else local:result('0','','',''))}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>Значение элемента 'Сумма перечисленных ДСВ общая' должно быть равно сумме значений 'элементов Сумма перечисленных ДСВ работника' и 'Сумма перечисленных ДСВ работодателя'</Описание>
<РезультатЗапроса>
{
local:getResult(if (local:numberNaN($inputList/РеестрДСВ/СуммаДСВРаботника) + local:numberNaN($inputList/РеестрДСВ/СуммаДСВРаботодателя) = $inputList/РеестрДСВ/СуммаДСВОбщая) then local:result('0','','','') else local:nodePosition($inputList/РеестрДСВ))}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>Значение элемента 'Сумма перечисленных ДСВ работника' должно быть равно сумме значений элементов 'Сумма перечисленных ДСВ работника' всех блоков 'Реестр ДСВ работодателя'</Описание>
<РезультатЗапроса>
{
local:getResult(if (not(local:notExistsOrEmpty($inputList/РеестрДСВ/СуммаДСВРаботника))) then if ($inputList/РеестрДСВ/СуммаДСВРаботника = round-half-to-even(sum($list/СуммаДСВРаботника),2)) then local:result('0','','','') else local:nodePosition($inputList/РеестрДСВ) else local:result('0','','',''))}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>Значение элемента 'Сумма перечисленных ДСВ работодателя' должно быть равно сумме значений элементов 'Сумма перечисленных ДСВ работодателя' всех блоков 'Реестр ДСВ работодателя'</Описание>
<РезультатЗапроса>
{
local:getResult(if (not(local:notExistsOrEmpty($inputList/РеестрДСВ/СуммаДСВРаботодателя))) then if ($inputList/РеестрДСВ/СуммаДСВРаботодателя = round-half-to-even(sum($list/СуммаДСВРаботодателя),2)) then local:result('0','','','') else local:nodePosition($inputList/РеестрДСВ) else local:result('0','','',''))}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
<Проверка ID="1">
<Описание>Блоки должны быть уникальны по значению элемента 'Страховой номер'</Описание>
<РезультатЗапроса>
{
local:getResult(if (count($list) = count(distinct-values($list/СтраховойНомер))) then local:result('0','','','') else local:nodePosition($list[1]))}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Блоков 'Реестр ДСВ работодателя' должно быть столько, сколько указано значением элемента 'Количество строк в реестре' блока 'Реестр ДСВ'</Описание>
<РезультатЗапроса>
{
local:getResult(if (count($list) = $inputList/РеестрДСВ/КоличествоСтрок) then local:result('0','','','') else local:nodePosition($inputList/РеестрДСВ/КоличествоСтрок))}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>При значении меньше 2011 элемента 'Год' блока 'Реестр ДСВ' блока 'Входящая опись реестра' хотя бы один из элементов 'Сумма перечисленных ДСВ работника' и 'Сумма перечисленных ДСВ работодателя' должен быть указан и быть больше 0</Описание>
<РезультатЗапроса>
{
local:getResult(if ($inputList/РеестрДСВ/Год < 2011) then for $l in $list return if ( (not(local:notExistsOrEmpty($l/СуммаДСВРаботника)) and $l/СуммаДСВРаботника > 0) or (not(local:notExistsOrEmpty($l/СуммаДСВРаботодателя)) and $l/СуммаДСВРаботодателя > 0) ) then local:result('0','','','') else local:nodePosition($l) else local:result('0','','',''))}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>При значении меньше 2011 элемента 'Год' блока 'Реестр ДСВ' блока 'Входящая опись реестра' элемент 'Сумма перечисленных ДСВ работника' должен быть указан</Описание>
<РезультатЗапроса>
{
local:getResult(if ($inputList/РеестрДСВ/Год < 2011) then for $l in $list return if (not(local:notExistsOrEmpty($l/СуммаДСВРаботника))) then local:result('0','','','') else local:nodePosition($l) else local:result('0','','',''))}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>При значении больше либо равном 2011 элемента 'Год' блока 'Реестр ДСВ' блока 'Входящая опись реестра' только один из элементов 'Сумма перечисленных ДСВ работника' и 'Сумма перечисленных ДСВ работодателя' должен быть указан и быть больше 0</Описание>
<РезультатЗапроса>
{
local:getResult(if ($inputList/РеестрДСВ/Год >= 2011) then for $l in $list return if ( (not(local:notExistsOrEmpty($l/СуммаДСВРаботника)) and $l/СуммаДСВРаботника > 0 and (local:notExistsOrEmpty($l/СуммаДСВРаботодателя) or $l/СуммаДСВРаботодателя = 0)) or (not(local:notExistsOrEmpty($l/СуммаДСВРаботодателя)) and $l/СуммаДСВРаботодателя > 0 and (local:notExistsOrEmpty($l/СуммаДСВРаботника) or $l/СуммаДСВРаботника = 0)) ) then local:result('0','','','') else local:nodePosition($l) else local:result('0','','',''))}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>Блок 'Работодатель' должен соответствовать блоку 'Составитель пачки' блока 'Входящая опись'</Описание>
<РезультатЗапроса>
{
local:getResult(for $l in $list return if (count($inputList/СоставительПачки/child::*) = count($l/Работодатель/child::*)) then for $c in $l/Работодатель/child::* return if ($c = $inputList/СоставительПачки/child::*[local:nodeIndex($l/Работодатель/child::*, $c)]) then local:result('0','','','') else
					local:result(local:nodePosition($c),'','СНИЛС, ФИО',concat($l/СтраховойНомер, ', ', local:getFIO($l/ФИО)))
					else
					local:result(local:nodePosition($l/Работодатель),'','СНИЛС, ФИО',concat($l/СтраховойНомер, ', ', local:getFIO($l/ФИО)))
					)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="7">
<Описание>Блок 'Страхователь' должен быть указан</Описание>
<РезультатЗапроса>
{
local:getResult(for $l in $list return if (not(local:notExistsOrEmpty($l/Работодатель/НаименованиеОрганизации)) and not(local:notExistsOrEmpty($l/Работодатель/РегистрационныйНомер))) then local:result('0','','','') else 
					local:result(local:nodePosition($l/Работодатель),'','СНИЛС, ФИО',concat($l/СтраховойНомер, ', ', local:getFIO($l/ФИО))))}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="8">
<Описание>Для блока 'ПлатежноеПоручение' 'Дата исполнения' должна быть датой, больше либо равной 'Дате поручения'</Описание>
<РезультатЗапроса>
{
local:getResult(let $draft := $inputList/РеестрДСВ/ПлатежноеПоручение return if (local:ddmmyyyy-to-date($draft/ДатаИсполненияПоручения) >= local:ddmmyyyy-to-date($draft/ДатаПоручения)) then local:result('0','','','') else local:nodePosition($draft))}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="9">
<Описание>Для блока 'ПлатежноеПоручение' 'Дата исполнения' и 'Дата поручения' не должны превышать текущую дату</Описание>
<РезультатЗапроса>
{
local:getResult(let $seq := ('ДатаИсполненияПоручения', 'ДатаПоручения') let $draft := $inputList/РеестрДСВ/ПлатежноеПоручение let $limitDate := xs:date(current-dateTime() + xs:dayTimeDuration('PT9H')) for $s in $seq return if (local:ddmmyyyy-to-date($draft/child::*[local-name(.) = $s]) <= $limitDate) then local:result('0','','','') else local:nodePosition($draft/child::*[local-name(.) = $s]))}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="10">
<Описание>Для блока 'ПлатежноеПоручение' 'Дата исполнения' и 'Дата поручения' не должны превышать 'Дату составления' блока 'Входящая опись'</Описание>
<РезультатЗапроса>
{
local:getResult(let $seq := ('ДатаИсполненияПоручения', 'ДатаПоручения') let $draft := $inputList/РеестрДСВ/ПлатежноеПоручение for $s in $seq return if (local:ddmmyyyy-to-date($draft/child::*[local-name(.) = $s]) <= local:ddmmyyyy-to-date($inputList/ДатаСоставления)) then local:result('0','','','') else local:nodePosition($draft/child::*[local-name(.) = $s]))}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
