declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $inputList:=$root/ПачкаВходящихДокументов/ВХОДЯЩАЯ_ОПИСЬ;
declare variable $list:=$root/ПачкаВходящихДокументов/ЗАЯВЛЕНИЕ_О_ДОБРОВОЛЬНОМ_ВСТУПЛЕНИИ_В_ПРАВООТНОШЕНИЯ_В_ЦЕЛЯХ_УПЛАТЫ_ДСВ;
declare variable $fio:=$list/ФИО;
declare variable $snils:=$list/СтраховойНомер;
declare variable $fileTitle:=$root/ЗаголовокФайла;
declare function local:nodeIndex($nodes as node()*, $nodeToFind as node()) as xs:integer
{
for $seq in (1 to count($nodes)) return $seq[$nodes[$seq] is
				$nodeToFind]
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
if (count($namespaces) > 0) then local:replacePathWithPrefixes(
				replace($path, local:escape-for-regex($namespaces[1]), if
				(local:all-whitespace($prefixes[1])) then '' else concat($prefixes[1], ':')),
				$namespaces[position() > 1], $prefixes[position() > 1]) else
				$path
};
declare function local:escape-for-regex($arg as xs:string?) as xs:string
{
replace($arg,
				'(\.|\[|\]|\\|\||\-|\^|\$|\?|\*|\+|\{|\}|\(|\))','\\$1')
};
declare function local:result($path as xs:string, $expected as xs:anyAtomicType, $objectName as xs:string, $objectValue as xs:anyAtomicType) as node()
{
if ($path = '0') then element {xs:QName("Результат")} { $path } else
				element {xs:QName("Результат")} { element {xs:QName("ПутьДоЭлемента")} { $path },
				element {xs:QName("ОжидаемоеЗначение")} { $expected }, element {xs:QName("Объект")}
				{ element {xs:QName("Наименование")} { $objectName }, element {xs:QName("Значение")}
				{ $objectValue } } }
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
let $result := if (not(exists($val)) or $val='') then
				local:result('0','','','') else number($val) return $result
};
declare function local:ddmmyyyy-to-date($dateString as xs:string?) as xs:date?
{
if (empty($dateString)) then () else if
				(not(matches($dateString,'^\D*(\d{2})\D*(\d{2})\D*(\d{4})\D*$'))) then () else
				xs:date(replace($dateString,'^\D*(\d{2})\D*(\d{2})\D*(\d{4})\D*$','$3-$2-$1'))
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
declare function local:getFIO($fio) as xs:string
{

				concat($fio/Фамилия, ' ', $fio/Имя, if (local:isEmpty($fio/Отчество)) then '' else concat(' ', $fio/Отчество))
			
};
<БлокПроверок ID="ВСЗЛ.ДСВ-1.1" name="Проверки заявления о добровольном вступлении в правоотношения в целях уплаты ДСВ">
<Проверка ID="2">
<Описание>При значении 'ОПФР-ПРОЧЕЕ' элемента Источник данных элементы 'Удостоверитель подписи застрахованного лица' и 'Дата отправки письма' должны быть указаны</Описание>
<РезультатЗапроса>
{
local:getResult(if ($fileTitle/ИсточникДанных = 'ОПФР-ПРОЧЕЕ') then for $l
					in $list return if (not(local:notExistsOrEmpty($l/Удостоверитель)) and
					not(local:notExistsOrEmpty($l/ДатаОтправки))) then () else
					local:nodePosition($l) else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>Блоки и элементы 'Номер по журналу регистрации', 'Дата регистрации' должны быть указаны при значении 'ОПФР-ПРОЧЕЕ', 'ОПФР-ЛИЧНО', 'ПОРТАЛ ГОСУСЛУГ' и 'МФЦ' элемента 'Источник данных'</Описание>
<РезультатЗапроса>
{
local:getResult(if ($fileTitle/ИсточникДанных = ('ОПФР-ПРОЧЕЕ',
					'ОПФР-ЛИЧНО', 'ПОРТАЛ ГОСУСЛУГ', 'МФЦ')) then for $l in $list return if
					(not(local:notExistsOrEmpty($l/НомерПоЖурналу)) and
					not(local:notExistsOrEmpty($l/ДатаРегистрацииДокумента))) then () else
					local:nodePosition($l) else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>'Дата заполнения' не должна превышать 'Дату отправки письма', а при ее отсутствии 'Дату регистрации'</Описание>
<РезультатЗапроса>
{
local:getResult(for $l in $list let $date := if
					(not(local:notExistsOrEmpty($l/ДатаОтправки))) then $l/ДатаОтправки else
					$l/ДатаРегистрацииДокумента return if (local:ddmmyyyy-to-date($l/ДатаЗаполнения)
					> local:ddmmyyyy-to-date($date)) then local:result(local:nodePosition($l/ДатаЗаполнения),'','СНИЛС, ФИО',concat($l/СтраховойНомер, ', ', local:getFIO($l/ФИО)))
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>'Дата отправки письма' не должна превышать 'Дату регистрации'</Описание>
<РезультатЗапроса>
{
local:getResult(for $l in $list return if
					(not(local:notExistsOrEmpty($l/ДатаОтправки))) then let $date := if
					(not(local:notExistsOrEmpty($l/ДатаРегистрацииДокумента))) then
					local:ddmmyyyy-to-date($l/ДатаРегистрацииДокумента) else xs:date('1900-01-01')
					return if (local:ddmmyyyy-to-date($l/ДатаОтправки) > $date) then
					local:result(local:nodePosition($l/ДатаОтправки),'','СНИЛС, ФИО',concat($l/СтраховойНомер, ', ', local:getFIO($l/ФИО)))
					 else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>'Дата заполнения', 'Дата отправки письма', 'Дата регистрации' не должны превышать текущую дату</Описание>
<РезультатЗапроса>
{
local:getResult(let $limitDate := xs:date(current-dateTime() +
					xs:dayTimeDuration('PT9H')) for $l in $list for $c in $l/child::*[local-name(.)
					= ('ДатаЗаполнения', 'ДатаОтправки', 'ДатаРегистрацииДокумента')] return if
					(local:ddmmyyyy-to-date($c) > $limitDate) then
					local:result(local:nodePosition($c),'','СНИЛС, ФИО',concat($l/СтраховойНомер, ', ', local:getFIO($l/ФИО)))
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="7">
<Описание>'Дата заполнения' не должна превышать 'Дату составления' пачки документов, указанную в блоке 'Входящая опись'</Описание>
<РезультатЗапроса>
{
local:getResult(for $l in $list return if
					(local:ddmmyyyy-to-date($l/ДатаЗаполнения) >
					local:ddmmyyyy-to-date($inputList/ДатаСоставления)) then
					local:result(local:nodePosition($l/ДатаЗаполнения),'','СНИЛС, ФИО',concat($l/СтраховойНомер, ', ', local:getFIO($l/ФИО))) else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="8">
<Описание>При значении 'МФЦ' элемента 'Источник данных' блока 'Заголовок файла' 4 символом 'Номера по журналу регистрации' должна быть буква 'C'</Описание>
<РезультатЗапроса>
{
local:getResult( if ($fileTitle/ИсточникДанных = 'МФЦ') then for $l in $list
					return if (not(local:notExistsOrEmpty($l/НомерПоЖурналу))) then if
					(substring($l/НомерПоЖурналу,4,1) = ('С', 'C')) then () else
					local:nodePosition($l/НомерПоЖурналу) else local:nodePosition($l) else
					())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="9">
<Описание>При значении 'ПОРТАЛ ГОСУСЛУГ' элемента 'Источник данных' блока 'Заголовок файла' 4 символом 'Номера по журналу регистрации' должна быть буква 'П'</Описание>
<РезультатЗапроса>
{
local:getResult(if ($fileTitle/ИсточникДанных = 'ПОРТАЛ ГОСУСЛУГ') then for
					$l in $list return if (not(local:notExistsOrEmpty($l/НомерПоЖурналу))) then if
					(substring($l/НомерПоЖурналу,4,1) = 'П') then () else
					local:nodePosition($l/НомерПоЖурналу) else local:nodePosition($l) else
					())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
