declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $info:=$root/ПачкаВходящихДокументов/КОНВЕРТАЦИЯ/СтажДоРегистрации/ПериодДеятельности;
declare variable $pathToFIOContainer:='ФИО';
declare variable $pathToSnilsContainer:='СтраховойНомер';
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
declare function local:ddmmyyyy-to-date($dateString as xs:string?) as xs:date?
{
if (empty($dateString)) then () else if (not(matches($dateString,'^\D*(\d{2})\D*(\d{2})\D*(\d{4})\D*$'))) then () else xs:date(replace($dateString,'^\D*(\d{2})\D*(\d{2})\D*(\d{4})\D*$','$3-$2-$1'))
};
declare function local:addDay($date as xs:date, $days as xs:integer) as xs:date
{
$date + xs:dayTimeDuration('P1D') * $days
};
declare function local:numberNaN($val) as xs:double
{
let $result := if (not(exists($val)) or local:all-whitespace(string($val))) then local:result('0','','','') else number($val) return $result
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
declare function local:name-test($testname as xs:string?, $names as xs:string*) as xs:boolean
{

				$testname = $names
				or
				$names = '*'
				or
				local:substring-after-if-contains($testname, ':') = (for $name in $names return substring-after($name, '*:'))
				or
				substring-before($testname, ':') = (for $name in $names[contains(., ':*')] return substring-before($name,':*'))
			
};
declare function local:getFIO($fio) as xs:string
{

				concat($fio/Фамилия, ' ', $fio/Имя, if (local:isEmpty($fio/Отчество)) then '' else concat(' ', $fio/Отчество))
			
};
declare function local:substring-before-if-contains($arg as xs:string?, $delim as xs:string) as xs:string?
{

				if (contains($arg, $delim)) then substring-before($arg, $delim)
				else $arg
			
};
declare function local:substring-after-if-contains($arg as xs:string?, $delim as xs:string) as xs:string?
{

				if (contains($arg, $delim)) then substring-after($arg, $delim)
				else $arg
			
};
declare function local:dynamic-path($parent as node(), $path as xs:string) as item()*
{

				let $nextStep := local:substring-before-if-contains($path, '/')
				let $restOfSteps := substring-after($path, '/')
				for $child in ($parent/*[local:name-test(name(), $nextStep)], $parent/@*[local:name-test(name(), substring-after($nextStep, '@'))])
				return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
				else $child
			
};
declare function local:get-path($parent as node(), $path as xs:string) as item()*
{

				let $resultPath := local:dynamic-path($parent, $path)
				return if (normalize-space(string($resultPath)) = '') then local:get-path($parent/parent::*, $path)
				else $resultPath
			
};
<БлокПроверок ID="ВСЗЛ.ПР.1" name="Блок проверок Период работы">
<БлокПроверок ID="1" name="Основная строка">
<Проверка ID="1">
<Описание>В блоке 'Особенности учета. Территориальные условия' при значении РКС, МКС, РКСМ или МКСР элемента 'Основание ТУ' элемент 'Коэффициент' должен быть больше нуля, если оба элемента 'Дата начала периода' и 'Дата конца периода' блока 'Основная строка' являются датами, меньшими 01.01.2002; должен отсутствовать, если оба элемента 'Дата начала периода' и 'Дата конца периода' блока 'Основная строка' являются датами, больше либо равными 01.01.2002 и меньшими 01.01.2010</Описание>
<РезультатЗапроса>
{
local:getResult(for $is in $info for $stg in $is/ВсеПериодыРаботы/ПериодРаботы let $ou := $stg/ОсновнаяСтрока/ОсобенностиУчета let $db := $stg/ОсновнаяСтрока/ДатаНачалаПериода let $de := $stg/ОсновнаяСтрока/ДатаКонцаПериода return if (local:valueInSequence($ou/ТерриториальныеУсловия/ОснованиеТУ, ('РКС', 'МКС', 'РКСМ', 'МКСР'))) then if (local:ddmmyyyy-to-date($db) < xs:date('2002-01-01') and local:ddmmyyyy-to-date($de) < xs:date('2002-01-01')) then if (local:numberNaN($ou/ТерриториальныеУсловия/Коэффициент) > 0) then () else
						let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
						let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
						return local:result(
						local:nodePosition(if (local:notExistsOrEmpty($ou/ТерриториальныеУсловия/Коэффициент)) then $ou/ТерриториальныеУсловия else $ou/ТерриториальныеУсловия/Коэффициент),
						'',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
						)
						else if (local:ddmmyyyy-to-date($db) >= xs:date('2002-01-01') and local:ddmmyyyy-to-date($db) < xs:date('2010-01-01') and local:ddmmyyyy-to-date($de) >= xs:date('2002-01-01') and local:ddmmyyyy-to-date($de) < xs:date('2010-01-01')) then if
					(local:notExistsOrEmpty($ou/ТерриториальныеУсловия/Коэффициент)) then () else
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($ou/ТерриториальныеУсловия/Коэффициент),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Блоки следуют в порядке возрастания значения элемента 'Номер строки' (пропуски номеров не допускаются)</Описание>
<РезультатЗапроса>
{
local:getResult(for $is in $info return if (count($is/ВсеПериодыРаботы/ПериодРаботы) > 0) then for $stg in $is/ВсеПериодыРаботы/ПериодРаботы let $pos := local:nodeIndex($is/ВсеПериодыРаботы/ПериодРаботы, $stg) return if ($pos != local:nodeIndex($is/ВсеПериодыРаботы/ПериодРаботы, $is/ВсеПериодыРаботы/ПериодРаботы[last()])) then let $num := data($stg/ОсновнаяСтрока/НомерСтроки) + 1 return if ($num != $is/ВсеПериодыРаботы/ПериодРаботы[$pos + 1]/ОсновнаяСтрока/НомерСтроки) then
						let $fio := local:get-path($is/parent::*, $pathToFIOContainer)
						let $snils := local:get-path($is/parent::*, $pathToSnilsContainer)
						return local:result(
						local:nodePosition($stg/ОсновнаяСтрока/НомерСтроки),
						'',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
						)
						else () else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>'Дата начала периода' не должна быть позже 'Даты конца периода'</Описание>
<РезультатЗапроса>
{
local:getResult(for $is in $info for $stg in $is/ВсеПериодыРаботы/ПериодРаботы let $db := $stg/ОсновнаяСтрока/ДатаНачалаПериода let $de := $stg/ОсновнаяСтрока/ДатаКонцаПериода return if (local:ddmmyyyy-to-date($db) > local:ddmmyyyy-to-date($de)) then
						let $fio := local:get-path($is/parent::*, $pathToFIOContainer)
						let $snils := local:get-path($is/parent::*, $pathToSnilsContainer)
						return local:result(
						local:nodePosition($db),
						'',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
						)
						else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>'Дата начала периода' последующего блока не должна превышать больше чем на единицу 'Дату конца периода' предыдущего блока</Описание>
<РезультатЗапроса>
{
local:getResult(for $is in $info return if (count($is/ВсеПериодыРаботы/ПериодРаботы) > 0) then for $stg in $is/ВсеПериодыРаботы/ПериодРаботы let $pos := local:nodeIndex($is/ВсеПериодыРаботы/ПериодРаботы, $stg) return if ($pos != local:nodeIndex($is/ВсеПериодыРаботы/ПериодРаботы, $is/ВсеПериодыРаботы/ПериодРаботы[last()])) then let $db := $is/ВсеПериодыРаботы/ПериодРаботы[$pos + 1]/ОсновнаяСтрока/ДатаНачалаПериода let $de := $stg/ОсновнаяСтрока/ДатаКонцаПериода return if (local:addDay(local:ddmmyyyy-to-date($de), 1) < local:ddmmyyyy-to-date($db)) then
						let $fio := local:get-path($is/parent::*, $pathToFIOContainer)
						let $snils := local:get-path($is/parent::*, $pathToSnilsContainer)
						return local:result(
						local:nodePosition($db),
						'',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
						)
						else () else () else ())}
</РезультатЗапроса>
<КодРезультата>10</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>'Дата начала периода' последующего блока должна быть больше 'Даты конца периода' предыдущего блока</Описание>
<РезультатЗапроса>
{
local:getResult(for $is in $info return if (count($is/ВсеПериодыРаботы/ПериодРаботы) > 0) then for $stg in $is/ВсеПериодыРаботы/ПериодРаботы let $pos := local:nodeIndex($is/ВсеПериодыРаботы/ПериодРаботы, $stg) return if ($pos != local:nodeIndex($is/ВсеПериодыРаботы/ПериодРаботы, $is/ВсеПериодыРаботы/ПериодРаботы[last()])) then let $db := $is/ВсеПериодыРаботы/ПериодРаботы[$pos + 1]/ОсновнаяСтрока/ДатаНачалаПериода let $de := $stg/ОсновнаяСтрока/ДатаКонцаПериода return if (local:ddmmyyyy-to-date($db) > local:ddmmyyyy-to-date($de)) then () else
						let $fio := local:get-path($is/parent::*, $pathToFIOContainer)
						let $snils := local:get-path($is/parent::*, $pathToSnilsContainer)
						return local:result(
						local:nodePosition($db),
						'',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
						)
						else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
<Проверка ID="1">
<Описание>Если указан блок 'Дополнительные строки', значение элемента 'Дополнительные строки. Количество' должно быть больше 0</Описание>
<РезультатЗапроса>
{
local:getResult(for $is in $info for $stg in $is/ВсеПериодыРаботы/ПериодРаботы return if (not(local:notExistsOrEmpty($stg/ДополнительныеСтроки))) then if ($stg/ДополнительныеСтроки/Количество <= 0) then
					let $fio := local:get-path($is/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($is/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($stg/ДополнительныеСтроки/Количество),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Если указан блок 'Дополнительные строки', блоков 'Дополнительные строки. Особенности учета' должно быть столько, сколько указано элементом 'Дополнительные строки. Количество'</Описание>
<РезультатЗапроса>
{
local:getResult(for $is in $info for $stg in $is/ВсеПериодыРаботы/ПериодРаботы return if (not(local:notExistsOrEmpty($stg/ДополнительныеСтроки))) then if ($stg/ДополнительныеСтроки/Количество != count($stg/ДополнительныеСтроки/ОсобенностиУчета)) then 
					let $fio := local:get-path($is/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($is/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($stg/ДополнительныеСтроки/Количество),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else () else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>Элемент 'Дополнительные строки. Особенности учета. Декрет-Дети' должен отсутствовать во всех блоках Дополнительные строки</Описание>
<РезультатЗапроса>
{
local:getResult(for $is in $info for $stg in $is/ВсеПериодыРаботы/ПериодРаботы for $ou in $stg/ДополнительныеСтроки/ОсобенностиУчета return if (not(local:notExistsOrEmpty($ou/ДекретДети))) then
					let $fio := local:get-path($is/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($is/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($ou/ДекретДети),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
