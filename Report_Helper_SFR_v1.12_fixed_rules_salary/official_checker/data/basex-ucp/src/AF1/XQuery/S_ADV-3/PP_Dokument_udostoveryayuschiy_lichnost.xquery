declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $anketa:=$root/ПачкаВходящихДокументов/ЗАЯВЛЕНИЕ_О_ДУБЛИКАТЕ;
declare variable $idCard:=$anketa//УдостоверяющийДокумент;
declare variable $anketaData:=$anketa//ИзменившиесяДанные;
declare variable $pathToFIOContainer:='ФИОизСтрахового';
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
declare function local:valueInSequence($value as xs:anyAtomicType?, $seq as xs:anyAtomicType*) as xs:boolean
{
$value = $seq
};
declare function local:ddmmyyyy-to-date($dateString as xs:string?) as xs:date?
{
if (empty($dateString)) then () else if (not(matches($dateString,'^\D*(\d{2})\D*(\d{2})\D*(\d{4})\D*$'))) then () else xs:date(replace($dateString,'^\D*(\d{2})\D*(\d{2})\D*(\d{4})\D*$','$3-$2-$1'))
};
declare function local:addYear($date as xs:date, $year as xs:integer) as xs:date
{
$date + xs:yearMonthDuration('P1Y') * $year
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
declare function local:repeat-string($stringToRepeat as xs:string?, $count as xs:integer) as xs:string
{
string-join((for $i in 1 to $count return $stringToRepeat),'')
};
declare function local:pad-integer-to-length($integerToPad as xs:anyAtomicType?, $length as xs:integer) as xs:string
{
concat (local:repeat-string( '0',$length - string-length(string($integerToPad))), string($integerToPad))
};
declare function local:getDateFromSpecial($specialDate) as xs:date
{
let $d := if (not(local:notExistsOrEmpty($specialDate/День)) and not($specialDate/День = ('0', '00'))) then local:pad-integer-to-length($specialDate/День,2) else '01' let $m := if (not(local:notExistsOrEmpty($specialDate/Месяц)) and not($specialDate/Месяц = ('0', '00'))) then local:pad-integer-to-length($specialDate/Месяц,2) else '01' let $y := $specialDate/Год return xs:date(concat($y,'-',$m,'-',$d))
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
				return if (normalize-space(string($resultPath)) = '') then
				if ($parent/parent::*) then
					local:get-path($parent/parent::*, $path)
					else ''
				else $resultPath
			
};
<БлокПроверок ID="ВСЗЛ.ДокУЛ.1" name="Документ удостоверяющий личность">
<Проверка ID="1">
<Описание>При указании в элементе 'Вид документа' значения 'ПАСПОРТ' Серия Римские цифры должна быть правильным числом, записанным римскими цифрами, в диапазоне от I до XLIX</Описание>
<РезультатЗапроса>
{
local:getResult(for $ic in $idCard return if ($ic/ТипУдостоверяющего = 'ПАСПОРТ' and not(local:notExistsOrEmpty($ic/Документ/СерияРимскиеЦифры))) then if (matches($ic/Документ/СерияРимскиеЦифры,'^(XL?|X{0,3})(V?I{0,3}|I[VX])$')) then () else 
					let $fio := local:get-path($ic/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ic/parent::*, $pathToSnilsContainer)
					return if ($snils) then
					local:result(
					local:nodePosition($ic/Документ/СерияРимскиеЦифры),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else 
					local:result(
					local:nodePosition($ic/Документ/СерияРимскиеЦифры),
					'',
					'ФИО',
					local:getFIO($fio)
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>При указании в элементе 'Вид документа' значения 'ПАСПОРТ' Серия Русские буквы должна содержать ровно 2 буквы русского алфавита</Описание>
<РезультатЗапроса>
{
local:getResult(for $ic in $idCard return if ($ic/ТипУдостоверяющего = 'ПАСПОРТ' and not(local:notExistsOrEmpty($ic/Документ/СерияРусскиеБуквы))) then if (string-length($ic/Документ/СерияРусскиеБуквы) = 2 and matches($ic/Документ/СерияРусскиеБуквы,'^[А-ЯЁа-яё]+$')) then () else 
					let $fio := local:get-path($ic/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ic/parent::*, $pathToSnilsContainer)
					return if ($snils) then
					local:result(
					local:nodePosition($ic/Документ/СерияРусскиеБуквы),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else 
					local:result(
					local:nodePosition($ic/Документ/СерияРусскиеБуквы),
					'',
					'ФИО',
					local:getFIO($fio)
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>При указании в элементе 'Вид документа' значения 'ПАСПОРТ РОССИИ' Серия Римские цифры должна содержать ровно 2 арабские цифры</Описание>
<РезультатЗапроса>
{
local:getResult(for $ic in $idCard return if ($ic/ТипУдостоверяющего = 'ПАСПОРТ РОССИИ' and not(local:notExistsOrEmpty($ic/Документ/СерияРимскиеЦифры))) then if (string-length($ic/Документ/СерияРимскиеЦифры) = 2 and matches($ic/Документ/СерияРимскиеЦифры,'^\d+$')) then () else 
					let $fio := local:get-path($ic/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ic/parent::*, $pathToSnilsContainer)
					return if ($snils) then
					local:result(
					local:nodePosition($ic/Документ/СерияРимскиеЦифры),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else 
					local:result(
					local:nodePosition($ic/Документ/СерияРимскиеЦифры),
					'',
					'ФИО',
					local:getFIO($fio)
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>При указании в элементе 'Вид документа' значения 'ПАСПОРТ РОССИИ' Серия Русские буквы должна содержать ровно 2 арабские цифры</Описание>
<РезультатЗапроса>
{
local:getResult(for $ic in $idCard return if ($ic/ТипУдостоверяющего = 'ПАСПОРТ РОССИИ' and not(local:notExistsOrEmpty($ic/Документ/СерияРусскиеБуквы))) then if (string-length($ic/Документ/СерияРусскиеБуквы) = 2 and matches($ic/Документ/СерияРусскиеБуквы,'^\d+$')) then () else 
					let $fio := local:get-path($ic/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ic/parent::*, $pathToSnilsContainer)
					return if ($snils) then
					local:result(
					local:nodePosition($ic/Документ/СерияРусскиеБуквы),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else 
					local:result(
					local:nodePosition($ic/Документ/СерияРусскиеБуквы),
					'',
					'ФИО',
					local:getFIO($fio)
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>При указании в элементе 'Вид документа' значения 'СВИД О РОЖД' Серия Римские цифры должна быть правильным числом, записанным римскими цифрами, в диапазоне от I до XLIX</Описание>
<РезультатЗапроса>
{
local:getResult(for $ic in $idCard return if ($ic/ТипУдостоверяющего = 'СВИД О РОЖД' and not(local:notExistsOrEmpty($ic/Документ/СерияРимскиеЦифры))) then if (matches($ic/Документ/СерияРимскиеЦифры,'^(XL?|X{0,3})(V?I{0,3}|I[VX])$')) then () else 
					let $fio := local:get-path($ic/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ic/parent::*, $pathToSnilsContainer)
					return if ($snils) then
					local:result(
					local:nodePosition($ic/Документ/СерияРимскиеЦифры),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else 
					local:result(
					local:nodePosition($ic/Документ/СерияРимскиеЦифры),
					'',
					'ФИО',
					local:getFIO($fio)
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>При указании в элементе 'Вид документа' значения 'СВИД О РОЖД' Серия Русские буквы должна содержать ровно 2 буквы русского алфавита</Описание>
<РезультатЗапроса>
{
local:getResult(for $ic in $idCard return if ($ic/ТипУдостоверяющего = 'СВИД О РОЖД' and not(local:notExistsOrEmpty($ic/Документ/СерияРусскиеБуквы))) then if (string-length($ic/Документ/СерияРусскиеБуквы) = 2 and matches($ic/Документ/СерияРусскиеБуквы,'^[А-ЯЁа-яё]+$')) then () else 
					let $fio := local:get-path($ic/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ic/parent::*, $pathToSnilsContainer)
					return if ($snils) then
					local:result(
					local:nodePosition($ic/Документ/СерияРусскиеБуквы),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else 
					local:result(
					local:nodePosition($ic/Документ/СерияРусскиеБуквы),
					'',
					'ФИО',
					local:getFIO($fio)
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="8">
<Описание>При указании в элементе 'Вид документа' значения 'УДОСТ ОФИЦЕРА' Серия Русские буквы должна содержать ровно 2 буквы русского алфавита</Описание>
<РезультатЗапроса>
{
local:getResult(for $ic in $idCard return if (local:valueInSequence($ic/ТипУдостоверяющего, ('УДОСТ ОФИЦЕРА')) and not(local:notExistsOrEmpty($ic/Документ/СерияРусскиеБуквы))) then if (string-length($ic/Документ/СерияРусскиеБуквы) = 2 and matches($ic/Документ/СерияРусскиеБуквы,'^[А-ЯЁа-яё]+$')) then () else 
					let $fio := local:get-path($ic/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ic/parent::*, $pathToSnilsContainer)
					return if ($snils) then
					local:result(
					local:nodePosition($ic/Документ/СерияРусскиеБуквы),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else 
					local:result(
					local:nodePosition($ic/Документ/СерияРусскиеБуквы),
					'',
					'ФИО',
					local:getFIO($fio)
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="9">
<Описание>При указании в элементе 'Вид документа' значения 'ВОЕННЫЙ БИЛЕТ', 'ПАСПОРТ МОРЯКА', 'ВОЕН БИЛЕТ ОЗ' Серия Русские буквы должна содержать ровно 2 буквы русского алфавита</Описание>
<РезультатЗапроса>
{
local:getResult(for $ic in $idCard return if (local:valueInSequence($ic/ТипУдостоверяющего, ('ВОЕННЫЙ БИЛЕТ', 'ПАСПОРТ МОРЯКА', 'ВОЕН БИЛЕТ ОЗ')) and not(local:notExistsOrEmpty($ic/Документ/СерияРусскиеБуквы))) then if (string-length($ic/Документ/СерияРусскиеБуквы) = 2 and matches($ic/Документ/СерияРусскиеБуквы,'^[А-ЯЁа-яё]+$')) then () else 
					let $fio := local:get-path($ic/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ic/parent::*, $pathToSnilsContainer)
					return if ($snils) then
					local:result(
					local:nodePosition($ic/Документ/СерияРусскиеБуквы),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else 
					local:result(
					local:nodePosition($ic/Документ/СерияРусскиеБуквы),
					'',
					'ФИО',
					local:getFIO($fio)
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="10">
<Описание>При указании в элементе 'Вид документа' значения 'ДИППАСПОРТ РФ', 'СЛУЖ ПАСПОРТ', 'ЗГПАСПОРТ РФ' Серия Русские буквы должна содержать ровно 2 арабские цифры</Описание>
<РезультатЗапроса>
{
local:getResult(for $ic in $idCard return if (local:valueInSequence($ic/ТипУдостоверяющего, ('ДИППАСПОРТ РФ', 'ЗГПАСПОРТ РФ', 'СЛУЖ ПАСПОРТ')) and not(local:notExistsOrEmpty($ic/Документ/СерияРусскиеБуквы))) then if (string-length($ic/Документ/СерияРусскиеБуквы) = 2 and matches($ic/Документ/СерияРусскиеБуквы,'^\d+$')) then () else 
					let $fio := local:get-path($ic/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ic/parent::*, $pathToSnilsContainer)
					return if ($snils) then
					local:result(
					local:nodePosition($ic/Документ/СерияРусскиеБуквы),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else 
					local:result(
					local:nodePosition($ic/Документ/СерияРусскиеБуквы),
					'',
					'ФИО',
					local:getFIO($fio)
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="12">
<Описание>При указании в элементе 'Вид документа' значения 'ВОЕННЫЙ БИЛЕТ', 'ПАСПОРТ МОРЯКА', 'ВОЕН БИЛЕТ ОЗ' элемент 'Номер' должен содержать в первой позиции арабскую цифру ноль</Описание>
<РезультатЗапроса>
{
local:getResult(for $ic in $idCard return if (local:valueInSequence($ic/ТипУдостоверяющего, ('ВОЕННЫЙ БИЛЕТ', 'ПАСПОРТ МОРЯКА', 'ВОЕН БИЛЕТ ОЗ')) and not(local:notExistsOrEmpty($ic/Документ/НомерУдостоверяющего))) then if (matches($ic/Документ/НомерУдостоверяющего, '^0')) then () else 
					let $fio := local:get-path($ic/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ic/parent::*, $pathToSnilsContainer)
					return if ($snils) then
					local:result(
					local:nodePosition($ic/Документ/НомерУдостоверяющего),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else 
					local:result(
					local:nodePosition($ic/Документ/НомерУдостоверяющего),
					'',
					'ФИО',
					local:getFIO($fio)
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="13">
<Описание>При указании в элементе 'Вид документа' значения 'ПАСПОРТ' Дата выдачи должна быть позже Даты рождения</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $ic in $idCard
						return if ($ic/ТипУдостоверяющего = 'ПАСПОРТ') then
							let $dateBirth := if (not(local:notExistsOrEmpty($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРождения))) then
								local:ddmmyyyy-to-date($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРождения)
								else if (not(local:notExistsOrEmpty($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРожденияОсобая))) then 
									local:getDateFromSpecial($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРожденияОсобая)
								else ()
							return if (local:notExistsOrEmpty($dateBirth)) then ()
							else
								if (local:ddmmyyyy-to-date($ic/Документ/ДатаВыдачи) > $dateBirth) then ()
								else 
								let $fio := local:get-path($ic/parent::*, $pathToFIOContainer)
								let $snils := local:get-path($ic/parent::*, $pathToSnilsContainer)
								return if ($snils) then
								local:result(
								local:nodePosition($ic/Документ/ДатаВыдачи),
								'',
								'СНИЛС, ФИО',
								concat($snils, ', ', local:getFIO($fio))
								)
								else 
								local:result(
								local:nodePosition($ic/Документ/ДатаВыдачи),
								'',
								'ФИО',
								local:getFIO($fio)
								)
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="14">
<Описание>При указании в элементе 'Вид документа' значения 'ПАСПОРТ РОССИИ' Дата выдачи должна быть позже Даты рождения</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $ic in $idCard
						return if ($ic/ТипУдостоверяющего = 'ПАСПОРТ РОССИИ') then
							let $dateBirth := if (not(local:notExistsOrEmpty($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРождения))) then
								local:ddmmyyyy-to-date($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРождения)
								else if (not(local:notExistsOrEmpty($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРожденияОсобая))) then 
									local:getDateFromSpecial($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРожденияОсобая)
								else ()
							return if (local:notExistsOrEmpty($dateBirth)) then ()
							else
								if (local:ddmmyyyy-to-date($ic/Документ/ДатаВыдачи) > $dateBirth) then ()
								else 
								let $fio := local:get-path($ic/parent::*, $pathToFIOContainer)
								let $snils := local:get-path($ic/parent::*, $pathToSnilsContainer)
								return if ($snils) then
								local:result(
								local:nodePosition($ic/Документ/ДатаВыдачи),
								'',
								'СНИЛС, ФИО',
								concat($snils, ', ', local:getFIO($fio))
								)
								else 
								local:result(
								local:nodePosition($ic/Документ/ДатаВыдачи),
								'',
								'ФИО',
								local:getFIO($fio)
								)
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="15">
<Описание>При указании в элементе 'Тип удостоверяющего' значения 'СВИД О РОЖД' Дата выдачи должна быть позже либо равна Дате рождения</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $ic in $idCard
						return if ($ic/ТипУдостоверяющего = 'СВИД О РОЖД') then
							let $dateBirth := if (not(local:notExistsOrEmpty($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРождения))) then
								local:ddmmyyyy-to-date($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРождения)
								else if (not(local:notExistsOrEmpty($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРожденияОсобая))) then 
									local:getDateFromSpecial($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРожденияОсобая)
								else ()
							return if (local:notExistsOrEmpty($dateBirth)) then ()
							else
								if (local:ddmmyyyy-to-date($ic/Документ/ДатаВыдачи) >= $dateBirth) then ()
								else 
								let $fio := local:get-path($ic/parent::*, $pathToFIOContainer)
								let $snils := local:get-path($ic/parent::*, $pathToSnilsContainer)
								return if ($snils) then
								local:result(
								local:nodePosition($ic/Документ/ДатаВыдачи),
								'',
								'СНИЛС, ФИО',
								concat($snils, ', ', local:getFIO($fio))
								)
								else 
								local:result(
								local:nodePosition($ic/Документ/ДатаВыдачи),
								'',
								'ФИО',
								local:getFIO($fio)
								)
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="17">
<Описание>При указании в элементе 'Вид документа' значения 'УДОСТ ОФИЦЕРА' Дата выдачи должна быть позже Даты рождения</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $ic in $idCard
						return if (local:valueInSequence($ic/ТипУдостоверяющего, ('УДОСТ ОФИЦЕРА'))) then
							let $dateBirth := if (not(local:notExistsOrEmpty($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРождения))) then
								local:ddmmyyyy-to-date($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРождения)
								else if (not(local:notExistsOrEmpty($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРожденияОсобая))) then 
									local:getDateFromSpecial($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРожденияОсобая)
								else ()
							return if (local:notExistsOrEmpty($dateBirth)) then ()
							else
								if (local:ddmmyyyy-to-date($ic/Документ/ДатаВыдачи) > $dateBirth)
								then () else 
								let $fio := local:get-path($ic/parent::*, $pathToFIOContainer)
								let $snils := local:get-path($ic/parent::*, $pathToSnilsContainer)
								return if ($snils) then
								local:result(
								local:nodePosition($ic/Документ/ДатаВыдачи),
								'',
								'СНИЛС, ФИО',
								concat($snils, ', ', local:getFIO($fio))
								)
								else 
								local:result(
								local:nodePosition($ic/Документ/ДатаВыдачи),
								'',
								'ФИО',
								local:getFIO($fio)
								)
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="18">
<Описание>При указании в элементе 'Вид документа' значения 'ВОЕННЫЙ БИЛЕТ', 'ПАСПОРТ МОРЯКА', 'ВОЕН БИЛЕТ ОЗ' Дата выдачи должна быть позже Даты рождения</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $ic in $idCard
						return if (local:valueInSequence($ic/ТипУдостоверяющего, ('ВОЕННЫЙ БИЛЕТ', 'ПАСПОРТ МОРЯКА', 'ВОЕН БИЛЕТ ОЗ'))) then
							let $dateBirth := if (not(local:notExistsOrEmpty($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРождения))) then
								local:ddmmyyyy-to-date($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРождения)
								else if (not(local:notExistsOrEmpty($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРожденияОсобая))) then 
									local:getDateFromSpecial($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРожденияОсобая)
								else ()
							return if (local:notExistsOrEmpty($dateBirth)) then ()
							else
								if (local:ddmmyyyy-to-date($ic/Документ/ДатаВыдачи) > $dateBirth) then ()
								else 
								let $fio := local:get-path($ic/parent::*, $pathToFIOContainer)
								let $snils := local:get-path($ic/parent::*, $pathToSnilsContainer)
								return if ($snils) then
								local:result(
								local:nodePosition($ic/Документ/ДатаВыдачи),
								'',
								'СНИЛС, ФИО',
								concat($snils, ', ', local:getFIO($fio))
								)
								else 
								local:result(
								local:nodePosition($ic/Документ/ДатаВыдачи),
								'',
								'ФИО',
								local:getFIO($fio)
								)
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="19">
<Описание>При указании в элементе 'Вид документа' значения 'ДИППАСПОРТ РФ', 'СЛУЖ ПАСПОРТ', 'ЗГПАСПОРТ РФ' Дата выдачи должна быть позже Даты рождения</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $ic in $idCard
						return if ($ic/ТипУдостоверяющего = ('ДИППАСПОРТ РФ', 'СЛУЖ ПАСПОРТ', 'ЗГПАСПОРТ РФ')) then
							let $dateBirth := if (not(local:notExistsOrEmpty($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРождения))) then
								local:ddmmyyyy-to-date($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРождения)
								else if (not(local:notExistsOrEmpty($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРожденияОсобая))) then 
									local:getDateFromSpecial($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРожденияОсобая)
								else ()
							return if (local:notExistsOrEmpty($dateBirth)) then ()
							else
								if (local:ddmmyyyy-to-date($ic/Документ/ДатаВыдачи) > $dateBirth) then ()
								else 
								let $fio := local:get-path($ic/parent::*, $pathToFIOContainer)
								let $snils := local:get-path($ic/parent::*, $pathToSnilsContainer)
								return if ($snils) then
								local:result(
								local:nodePosition($ic/Документ/ДатаВыдачи),
								'',
								'СНИЛС, ФИО',
								concat($snils, ', ', local:getFIO($fio))
								)
								else 
								local:result(
								local:nodePosition($ic/Документ/ДатаВыдачи),
								'',
								'ФИО',
								local:getFIO($fio)
								)
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="20">
<Описание>При указании в элементе 'Вид документа' значения 'СПРАВКА ОБ ОСВ', 'ИНПАСПОРТ', 'СВИД БЕЖЕНЦА', 'ВИД НА ЖИТЕЛЬ', 'УДОСТ БЕЖЕНЦА', 'ВРЕМ УДОСТ', 'ПРОЧЕЕ' Дата выдачи должна быть позже Даты рождения</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $ic in $idCard
						return if (local:valueInSequence($ic/ТипУдостоверяющего, ('СПРАВКА ОБ ОСВ', 'ИНПАСПОРТ', 'СВИД БЕЖЕНЦА', 'ВИД НА ЖИТЕЛЬ', 'УДОСТ БЕЖЕНЦА', 'ВРЕМ УДОСТ', 'ПРОЧЕЕ'))) then
							let $dateBirth := if (not(local:notExistsOrEmpty($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРождения))) then
								local:ddmmyyyy-to-date($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРождения)
								else if (not(local:notExistsOrEmpty($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРожденияОсобая))) then 
									local:getDateFromSpecial($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРожденияОсобая)
								else ()
							return if (local:notExistsOrEmpty($dateBirth)) then ()
							else
								if (local:ddmmyyyy-to-date($ic/Документ/ДатаВыдачи) > $dateBirth) then ()
								else 
								let $fio := local:get-path($ic/parent::*, $pathToFIOContainer)
								let $snils := local:get-path($ic/parent::*, $pathToSnilsContainer)
								return if ($snils) then
								local:result(
								local:nodePosition($ic/Документ/ДатаВыдачи),
								'',
								'СНИЛС, ФИО',
								concat($snils, ', ', local:getFIO($fio))
								)
								else 
								local:result(
								local:nodePosition($ic/Документ/ДатаВыдачи),
								'',
								'ФИО',
								local:getFIO($fio)
								)
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="21">
<Описание>Дата рождения должна быть как минимум на 14 лет раньше 'Даты выдачи' 'ПАСПОРТА' или 'ПАСПОРТА РОССИИ'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $ic in $idCard
						return if (local:valueInSequence($ic/ТипУдостоверяющего, ('ПАСПОРТ', 'ПАСПОРТ РОССИИ'))) then
							let $dateBirthNode := if (not(local:notExistsOrEmpty($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРождения))) then
								$anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРождения
								else if (not(local:notExistsOrEmpty($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРожденияОсобая))) then 
									$anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРожденияОсобая
								else ()
							let $dateBirth := if (not(local:notExistsOrEmpty($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРождения))) then
								local:ddmmyyyy-to-date($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРождения)
								else if (not(local:notExistsOrEmpty($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРожденияОсобая))) then 
									local:getDateFromSpecial($anketaData[position() = local:nodeIndex($idCard, $ic)]/ДатаРожденияОсобая)
								else ()
							return if (local:notExistsOrEmpty($dateBirthNode)) then ()
							else
								if (local:addYear($dateBirth, 14) > local:ddmmyyyy-to-date($ic/Документ/ДатаВыдачи)) then 
								let $fio := local:get-path($ic/parent::*, $pathToFIOContainer)
								let $snils := local:get-path($ic/parent::*, $pathToSnilsContainer)
								return if ($snils) then
								local:result(
								local:nodePosition($dateBirthNode),
								'',
								'СНИЛС, ФИО',
								concat($snils, ', ', local:getFIO($fio))
								)
								else 
								local:result(
								local:nodePosition($dateBirthNode),
								'',
								'ФИО',
								local:getFIO($fio)
								)
								else ()
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="22">
<Описание>При указании в элементе 'Тип удостоверяющего' значений 'ПАСПОРТ', 'ПАСПОРТ РОССИИ', 'СВИД О РОЖД' должны быть заполнены элементы 'Документ. Серия Римские цифры', 'Документ. Серия Русские буквы', 'Документ. Номер удостоверяющего'</Описание>
<РезультатЗапроса>
{
local:getResult(for $ic in $idCard return if (local:valueInSequence($ic/ТипУдостоверяющего, ('ПАСПОРТ', 'ПАСПОРТ РОССИИ', 'СВИД О РОЖД'))) then if (not(local:notExistsOrEmpty($ic/Документ/СерияРимскиеЦифры)) and not(local:notExistsOrEmpty($ic/Документ/СерияРусскиеБуквы)) and not(local:notExistsOrEmpty($ic/Документ/НомерУдостоверяющего))) then () else 
					let $fio := local:get-path($ic/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ic/parent::*, $pathToSnilsContainer)
					return if ($snils) then
					local:result(
					local:nodePosition($ic/Документ),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else 
					local:result(
					local:nodePosition($ic/Документ),
					'',
					'ФИО',
					local:getFIO($fio)
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="23">
<Описание>При указании в элементе 'Тип удостоверяющего' значений 'УДОСТ ОФИЦЕРА', 'ВОЕННЫЙ БИЛЕТ', 'ПАСПОРТ МОРЯКА', 'ВОЕН БИЛЕТ ОЗ', 'ДИППАСПОРТ РФ', 'СЛУЖ ПАСПОРТ', 'ЗГПАСПОРТ РФ' должны быть заполнены элементы 'Документ. Серия Русские буквы', 'Документ. Номер удостоверяющего'</Описание>
<РезультатЗапроса>
{
local:getResult(for $ic in $idCard return if (local:valueInSequence($ic/ТипУдостоверяющего, ('УДОСТ ОФИЦЕРА', 'ВОЕННЫЙ БИЛЕТ', 'ПАСПОРТ МОРЯКА', 'ВОЕН БИЛЕТ ОЗ', 'ДИППАСПОРТ РФ', 'СЛУЖ ПАСПОРТ', 'ЗГПАСПОРТ РФ'))) then if (not(local:notExistsOrEmpty($ic/Документ/СерияРусскиеБуквы)) and not(local:notExistsOrEmpty($ic/Документ/НомерУдостоверяющего))) then () else 
					let $fio := local:get-path($ic/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ic/parent::*, $pathToSnilsContainer)
					return if ($snils) then
					local:result(
					local:nodePosition($ic/Документ),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else 
					local:result(
					local:nodePosition($ic/Документ),
					'',
					'ФИО',
					local:getFIO($fio)
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="24">
<Описание>Элемент Документ. Наименование удостоверяющего должен быть указан словами</Описание>
<РезультатЗапроса>
{
local:getResult(for $ic in $idCard return if (matches($ic/Документ/НаименованиеУдостоверяющего, '^[a-zA-Zа-яА-ЯёЁ :\-,\./\(\)]*$')) then () else 
					let $fio := local:get-path($ic/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ic/parent::*, $pathToSnilsContainer)
					return if ($snils) then
					local:result(
					local:nodePosition($ic/Документ/НаименованиеУдостоверяющего),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else 
					local:result(
					local:nodePosition($ic/Документ/НаименованиеУдостоверяющего),
					'',
					'ФИО',
					local:getFIO($fio)
					)
					)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="25">
<Описание>Значения элементов 'ТипУдостоверяющего' и 'НаименованиеУдостоверяющего' должны совпадать для всех видов документов, кроме типа 'ПРОЧЕЕ'</Описание>
<РезультатЗапроса>
{
local:getResult(if (count($idCard[ТипУдостоверяющего != 'ПРОЧЕЕ']) > 0) then for $ic in $idCard[ТипУдостоверяющего != 'ПРОЧЕЕ'] return if ($ic/ТипУдостоверяющего = $ic/Документ/НаименованиеУдостоверяющего) then () else 
					let $fio := local:get-path($ic/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ic/parent::*, $pathToSnilsContainer)
					return if ($snils) then
					local:result(
					local:nodePosition($ic/Документ/НаименованиеУдостоверяющего),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else 
					local:result(
					local:nodePosition($ic/Документ/НаименованиеУдостоверяющего),
					'',
					'ФИО',
					local:getFIO($fio)
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
