declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $inputList:=$root/ПачкаВходящихДокументов/ВХОДЯЩАЯ_ОПИСЬ;
declare variable $packDoc:=$root/ПачкаВходящихДокументов;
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
declare function local:leaf-elements($root as node()?) as element()*
{
$root/descendant-or-self::*[not(*)]
};
declare function local:ddmmyyyy-to-date($dateString as xs:string?) as xs:date?
{
if (empty($dateString)) then () else if (not(matches($dateString,'^\D*(\d{2})\D*(\d{2})\D*(\d{4})\D*$'))) then () else xs:date(replace($dateString,'^\D*(\d{2})\D*(\d{2})\D*(\d{4})\D*$','$3-$2-$1'))
};
declare function local:addMonth($date as xs:date, $month as xs:integer) as xs:date
{
$date + xs:yearMonthDuration('P1M') * $month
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
<БлокПроверок ID="ВСЗЛ.ВД.1" name="Блок общих проверок всех входящих документов">
<Проверка ID="1">
<Описание>При значении 'ПОРТАЛ ГОСУСЛУГ' или 'АГЕНТ ПОРТАЛА ПФР' элемента 'Источник данных' блока 'Заголовок файла' в составе имени файла после символов 'DPT-' должна быть указана дата формирования файла, соответствующая Дате составления пачки документов, указанная в блоке 'Входящая опись', в следующем формате: '00ддмм'</Описание>
<РезультатЗапроса>
{
local:getResult(if ($fileTitle/ИсточникДанных = ('ПОРТАЛ ГОСУСЛУГ', 'АГЕНТ ПОРТАЛА ПФР')) then let $checkValue := concat('00', substring(xs:string($inputList/ДатаСоставления),1,2), substring(xs:string($inputList/ДатаСоставления),4,2)) return if (substring($root/ИмяФайла,49,6) = $checkValue) then () else local:nodePosition($root/ИмяФайла) else ())}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>При значении 'ОПФР-ЛИЧНО' элемента 'Источник данных' элемент 'Тип документа' блока 'Наличие документа' блока 'Состав документов' блока 'Входящая опись' должен принимать одно из допустимых значений: 'АНКЕТА_ЗЛ', 'ЗАЯВЛЕНИЕ_ОБ_ОБМЕНЕ', 'ЗАЯВЛЕНИЕ_О_ДУБЛИКАТЕ', 'ЗАЯВЛЕНИЕ_О_ДОБРОВОЛЬНОМ_ВСТУПЛЕНИИ_В_ПРАВООТНОШЕНИЯ_В_ЦЕЛЯХ_УПЛАТЫ_ДСВ'</Описание>
<РезультатЗапроса>
{
local:getResult(if ($fileTitle/ИсточникДанных = ('ОПФР-ЛИЧНО')) then let $seq := ('АНКЕТА_ЗЛ', 'ЗАЯВЛЕНИЕ_ОБ_ОБМЕНЕ', 'ЗАЯВЛЕНИЕ_О_ДУБЛИКАТЕ', 'ЗАЯВЛЕНИЕ_О_ДОБРОВОЛЬНОМ_ВСТУПЛЕНИИ_В_ПРАВООТНОШЕНИЯ_В_ЦЕЛЯХ_УПЛАТЫ_ДСВ') for $docs in $inputList/СоставДокументов/НаличиеДокументов return if ($docs/ТипДокумента = $seq) then () else local:nodePosition($docs/ТипДокумента) else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>При значении 'СТРАХОВАТЕЛЬ' элемента 'Источник данных' элемент 'Тип документа' блока 'Наличие документа' блока 'Состав документов' блока 'Входящая опись' должен принимать одно из допустимых значений: 'АНКЕТА_ЗЛ', 'ЗАЯВЛЕНИЕ_ОБ_ОБМЕНЕ', 'ЗАЯВЛЕНИЕ_О_ДУБЛИКАТЕ', 'КОНВЕРТАЦИЯ', 'ЗАЯВЛЕНИЕ_О_ДОБРОВОЛЬНОМ_ВСТУПЛЕНИИ_В_ПРАВООТНОШЕНИЯ_В_ЦЕЛЯХ_УПЛАТЫ_ДСВ', 'РЕЕСТР_ДСВ_РАБОТОДАТЕЛЬ'</Описание>
<РезультатЗапроса>
{
local:getResult(if ($fileTitle/ИсточникДанных = ('СТРАХОВАТЕЛЬ')) then let $seq := ('АНКЕТА_ЗЛ', 'ЗАЯВЛЕНИЕ_ОБ_ОБМЕНЕ', 'ЗАЯВЛЕНИЕ_О_ДУБЛИКАТЕ', 'КОНВЕРТАЦИЯ', 'ЗАЯВЛЕНИЕ_О_ДОБРОВОЛЬНОМ_ВСТУПЛЕНИИ_В_ПРАВООТНОШЕНИЯ_В_ЦЕЛЯХ_УПЛАТЫ_ДСВ', 'РЕЕСТР_ДСВ_РАБОТОДАТЕЛЬ') for $docs in $inputList/СоставДокументов/НаличиеДокументов return if ($docs/ТипДокумента = $seq) then () else local:nodePosition($docs/ТипДокумента) else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>При значении 'ПОРТАЛ ГОСУСЛУГ' элемента 'Источник данных' элемент 'Тип документа' блока 'Наличие документа' блока 'Состав документов' блока 'Входящая опись' должен принимать одно из допустимых значений: 'ЗАЯВЛЕНИЕ_О_ДОБРОВОЛЬНОМ_ВСТУПЛЕНИИ_В_ПРАВООТНОШЕНИЯ_В_ЦЕЛЯХ_УПЛАТЫ_ДСВ'</Описание>
<РезультатЗапроса>
{
local:getResult(if ($fileTitle/ИсточникДанных = ('ПОРТАЛ ГОСУСЛУГ')) then let $seq := ('ЗАЯВЛЕНИЕ_О_ДОБРОВОЛЬНОМ_ВСТУПЛЕНИИ_В_ПРАВООТНОШЕНИЯ_В_ЦЕЛЯХ_УПЛАТЫ_ДСВ') for $docs in $inputList/СоставДокументов/НаличиеДокументов return if ($docs/ТипДокумента = $seq) then () else local:nodePosition($docs/ТипДокумента) else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>'Тип документов' должен соответствовать указанному значению во входящей описи</Описание>
<РезультатЗапроса>
{
local:getResult(if (exists($inputList)) then let $seq := distinct-values($inputList/СоставДокументов/НаличиеДокументов/ТипДокумента) for $doc in $packDoc/child::*[local-name(.) != local-name($inputList)] return if (local-name($doc) = $seq) then () else local:nodePosition($doc) else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>'Количество документов' должно соответствовать указанному значению во входящей описи</Описание>
<РезультатЗапроса>
{
local:getResult(if (exists($inputList)) then for $doc in $inputList/СоставДокументов/НаличиеДокументов return if (count($packDoc/child::*[local-name(.) = $doc/ТипДокумента]) = $doc/Количество) then () else local:nodePosition($doc/Количество) else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="7">
<Описание>Все символьные элементы всех входящих документов, за исключением латинской части серии документа, наименования организации, обособленного подразделения и имени файла вводятся буквами русского алфавита</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $nodes := ('СерияРимскиеЦифры', 'ИмяФайла', 'НаименованиеОрганизации', 'НаименованиеКраткое', 'НаименованиеПодразделения', 'ГородРождения', 'РайонРождения', 'РегионРождения', 'СтранаРождения', 'Фамилия', 'Имя', 'Отчество')
					for $fs in $packDoc/child::* 
						for $item in local:leaf-elements($fs) 							 
							return if (not(local-name($item) = $nodes)) then 
										if (number($item) != number($item)) then 
											if (matches($item, '^[А-ЯЁа-яё0-9_/ \-.:№;,"\(\)\\\[\]!#\$%\+\{\}@'']*$')) 
											then () 
											else local:nodePosition($item) 
										else () 
									else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="8">
<Описание>Обязательные атрибуты блока должны иметь значение: Окружение = 'В составе файла' Стадия = 'До обработки'</Описание>
<РезультатЗапроса>
{
local:getResult(let $env := data($packDoc/@Окружение) let $stage := data($packDoc/@Стадия) return if ($env = 'В составе файла' and $stage = 'До обработки') then () else local:nodePosition($packDoc))}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="9">
<Описание>Год представления сведений в составе элемента Имя файла должен соответствовать либо году из элемента Дата составления пачки документов, либо элементу Год блока Отчетный период</Описание>
<РезультатЗапроса>
{
local:getResult(let $year := xs:integer(substring($root/ИмяФайла,11,4)) return if ($year = year-from-date(local:ddmmyyyy-to-date($inputList/ДатаСоставления))) then () else if (not(local:notExistsOrEmpty($inputList/ОтчетныйПериод))) then if ($inputList/ОтчетныйПериод/Год = $year) then () else local:nodePosition($root/ИмяФайла) else local:nodePosition($root/ИмяФайла))}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="10">
<Описание>Дата составления пачки документов должна быть меньше текущей даты не более чем на 10 календарных месяцев</Описание>
<РезультатЗапроса>
{
local:getResult(let $limitDate := xs:date(current-dateTime() + xs:dayTimeDuration('PT9H')) return if (local:addMonth(local:ddmmyyyy-to-date($inputList/ДатаСоставления), 10) >= $limitDate) then () else local:nodePosition($inputList/ДатаСоставления))}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="11">
<Описание>Дата составления пачки документов не должна превышать текущую дату</Описание>
<РезультатЗапроса>
{
local:getResult(let $limitDate := xs:date(current-dateTime() + xs:dayTimeDuration('PT9H')) return if (local:ddmmyyyy-to-date($inputList/ДатаСоставления) <= $limitDate) then () else local:nodePosition($inputList/ДатаСоставления))}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="13">
<Описание>При значении 'АГЕНТ ПОРТАЛА ПФР' элемента 'Источник данных' элемент 'Тип документа' блока 'Наличие документа' блока 'Состав документов' блока 'Входящая опись' должен принимать одно из допустимых значений: 'ЗАЯВЛЕНИЕ_О_ДОБРОВОЛЬНОМ_ВСТУПЛЕНИИ_В_ПРАВООТНОШЕНИЯ_В_ЦЕЛЯХ_УПЛАТЫ_ДСВ', 'ЗАЯВЛЕНИЕ_О ВЫБОРЕ_УК', 'ЗАЯВЛЕНИЕ_О_ВЫБОРЕ_НПФ', 'ЗАЯВЛЕНИЕ_О_ПЕРЕХОДЕ_ИЗ_НПФ_УК', 'ЗАЯВЛЕНИЕ_О_СМЕНЕ_НПФ', 'ЗАПРОС_ВЫПИСКИ_УНИФИЦИРОВАННЫЙ'</Описание>
<РезультатЗапроса>
{
local:getResult(if ($fileTitle/ИсточникДанных = ('АГЕНТ ПОРТАЛА ПФР')) then let $seq := ('ЗАЯВЛЕНИЕ_О_ДОБРОВОЛЬНОМ_ВСТУПЛЕНИИ_В_ПРАВООТНОШЕНИЯ_В_ЦЕЛЯХ_УПЛАТЫ_ДСВ', 'ЗАЯВЛЕНИЕ_О ВЫБОРЕ_УК', 'ЗАЯВЛЕНИЕ_О_ВЫБОРЕ_НПФ', 'ЗАЯВЛЕНИЕ_О_ПЕРЕХОДЕ_ИЗ_НПФ_УК', 'ЗАЯВЛЕНИЕ_О_СМЕНЕ_НПФ', 'ЗАПРОС_ВЫПИСКИ_УНИФИЦИРОВАННЫЙ') for $docs in $inputList/СоставДокументов/НаличиеДокументов return if ($docs/ТипДокумента = $seq) then () else local:nodePosition($docs/ТипДокумента) else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="14">
<Описание>Элемент ТипФайла должен принимать значение 'ВНЕШНИЙ'</Описание>
<РезультатЗапроса>
{
local:getResult(if ($fileTitle/ТипФайла ='ВНЕШНИЙ') then () else local:nodePosition($fileTitle))}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="15">
<Описание>При значении атрибута 'Стадия' = 'До обработки' элемент НомерВпачке должен указываться</Описание>
<РезультатЗапроса>
{
local:getResult(for $indoc in $packDoc/child::* return if (data($packDoc/@Стадия) = 'До обработки') then let $num:=$indoc/НомерВпачке return if (not(exists($num))) then local:nodePosition($indoc) else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
