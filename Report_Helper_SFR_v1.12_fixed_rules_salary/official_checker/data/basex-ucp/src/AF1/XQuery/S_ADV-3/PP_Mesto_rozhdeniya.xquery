declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $anketa:=$root/ПачкаВходящихДокументов/ЗАЯВЛЕНИЕ_О_ДУБЛИКАТЕ;
declare variable $placeBirth:=$anketa//ИзменившиесяДанные/МестоРождения;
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
declare function local:substring-after-last($arg as xs:string?, $delim as xs:string) as xs:string
{
replace($arg, concat('^.*', local:escape-for-regex($delim)), '')
};
declare function local:isRomanDigit($arg as xs:string) as xs:boolean
{
matches($arg, '^(M{0,3})(D?C{0,3}|C[DM])(L?X{0,3}|X[LC])(V?I{0,3}|I[VX])$')
};
declare function local:string-ends-with($arg1 as xs:string, $arg2 as xs:string) as xs:boolean
{
substring($arg1, string-length($arg1) - string-length($arg2) + 1) = $arg2
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
declare function local:nodeType($element) as xs:integer
{
let $cond0 := local:isEmpty($element)
				let $cond1 := matches($element, "^[a-zA-Z0-9. ;#%!',~@=\?\^\*\+\{\}\[\]/\\\-\(\)]*$")
				let $cond2 := matches($element, "^[А-Яа-яЁё0-9. ;#%!',~@=\?\^\*\+\{\}\[\]/\\\-\(\)]*$")
				let $seq := tokenize(normalize-space(replace($element, "[А-Яа-яЁё. ;#%!',~@=\?\^\*\+\{\}\[\]/\\\-\(\)]", " ")), '\s')
				let $cond3 := sum(for $i in $seq return if (local:isRomanDigit($i)) then 0 else 1) = 0
				return
					if ($cond0) then 0
					else if ($cond1) then 1
					else if ($cond2 or $cond3) then 2
					else 0
};
declare function local:isRomanDigitInWorld($arg as xs:string) as xs:boolean
{
let $latinsOnly := normalize-space(replace($arg, "[А-Яа-яЁё. ;#%!',~@=\?\^\*\+\{\}\[\]/\\\-\(\)]", " "))
				return
					not(local:all-whitespace($latinsOnly))
					and local:isRomanDigit($latinsOnly)
					and string-length($latinsOnly) != string-length($arg)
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
<БлокПроверок ID="ВСЗЛ.МР.1" name="Место рождения">
<Проверка ID="1">
<Описание>Должен быть указан хотя бы один из элементов 'Город рождения', 'Район рождения', 'Регион рождения' и 'Страна рождения' при значении 'СТАНДАРТНОЕ' в элементе 'Тип места рождения'</Описание>
<РезультатЗапроса>
{
local:getResult(for $pb in $placeBirth return if ($pb/ТипМестаРождения = 'СТАНДАРТНОЕ') then if (local:notExistsOrEmpty($pb/ГородРождения) and local:notExistsOrEmpty($pb/РайонРождения) and local:notExistsOrEmpty($pb/РегионРождения) and local:notExistsOrEmpty($pb/СтранаРождения)) then 
					let $fio := local:get-path($pb/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($pb/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($pb),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
(:<Проверка ID="2">
<Описание>При указании в элементе 'Тип места рождения' значения 'СТАНДАРТНОЕ' в элементе 'Город рождения' не допускается указание типа населенного пункта, для чего проверяется первое слово на совпадение с 'Г', 'Г.', 'ГОР', 'ГОР.', 'ГОРОД', 'С', 'С.', 'СЕЛО', 'Д', 'Д.', 'ДЕР', 'ДЕР.', 'ДЕРЕВНЯ', 'пгт', 'ПОС', 'ПОС.', 'ПОСЕЛОК', 'ПОСЕЛОК ГОРОДСКОГО ТИПА', 'С/Х', 'СОВХОЗ', 'К/Х', 'КОЛХОЗ', 'СТ', 'СТ.', 'СТАНЦИЯ', 'СТАНИЦА', 'Х-Р', 'ХУТОР', 'ИМ', 'ИМ.', 'ИМЕНИ'</Описание>
<РезультатЗапроса>
{
local:getResult(let $seq := ('Г ', 'Г.', 'ГОР ', 'ГОР.', 'ГОРОД ', 'С ', 'С.', 'СЕЛО ', 'Д ', 'Д.', 'ДЕР ', 'ДЕР.', 'ДЕРЕВНЯ ', 'пгт ', 'ПОС ', 'ПОС.', 'ПОСЕЛОК ', 'ПОСЕЛОК ГОРОДСКОГО ТИПА ', 'С/Х ', 'СОВХОЗ ', 'К/Х ', 'КОЛХОЗ ', 'СТ ', 'СТ.', 'СТАНЦИЯ ', 'СТАНИЦА ', 'Х-Р ', 'ХУТОР ', 'ИМ ', 'ИМ.', 'ИМЕНИ ') for $pb in $placeBirth return if ($pb/ТипМестаРождения = 'СТАНДАРТНОЕ') then if (not(local:notExistsOrEmpty($pb/ГородРождения))) then for $s in $seq return if (starts-with($pb/ГородРождения, $s)) then 
					let $fio := local:get-path($pb/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($pb/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($pb/ГородРождения),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					 else () else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>:)
(:<Проверка ID="3">
<Описание>При указании в элементе 'Тип места рождения' значения 'СТАНДАРТНОЕ' не должно быть указано слово 'район' для чего не должно быть в первом и последнем слове элемента 'Район рождения' совпадений с: 'РАЙОН', 'РАЙОНА', 'Р-Н', 'Р-НА', 'Р-ОН', 'Р-ОНА', 'РАЙ', 'РАЙ.'</Описание>
<РезультатЗапроса>
{
local:getResult(let $seq := ('РАЙОН', 'РАЙОНА', 'Р-Н', 'Р-НА', 'Р-ОН', 'Р-ОНА', 'РАЙ', 'РАЙ.') for $pb in $placeBirth return if ($pb/ТипМестаРождения = 'СТАНДАРТНОЕ') then if (not(local:notExistsOrEmpty($pb/РайонРождения))) then for $s in $seq return if (starts-with($pb/РайонРождения, $s) or local:string-ends-with($pb/РайонРождения, $s)) then 
					let $fio := local:get-path($pb/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($pb/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($pb/РайонРождения),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else () else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>:)
<Проверка ID="4">
<Описание>При указании в элементе 'Тип места рождения' значения 'СТАНДАРТНОЕ' элемент 'Район рождения' должен оканчиваться на 'Й'</Описание>
<РезультатЗапроса>
{
local:getResult(for $pb in $placeBirth return if ($pb/ТипМестаРождения = 'СТАНДАРТНОЕ') then if (not(local:notExistsOrEmpty($pb/РайонРождения))) then if (local:string-ends-with($pb/РайонРождения,'Й')) then () else 
					let $fio := local:get-path($pb/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($pb/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($pb/РайонРождения),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else () else ())}
</РезультатЗапроса>
<КодРезультата>10</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>При указании в элементе 'Тип места рождения' значения 'СТАНДАРТНОЕ' если указан элемент 'Район рождения', то должен быть указан и элемент 'Регион рождения'</Описание>
<РезультатЗапроса>
{
local:getResult(for $pb in $placeBirth return if ($pb/ТипМестаРождения = 'СТАНДАРТНОЕ') then if (not(local:notExistsOrEmpty($pb/РайонРождения))) then if (local:notExistsOrEmpty($pb/РегионРождения)) then 
					let $fio := local:get-path($pb/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($pb/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($pb/РайонРождения),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else () else () else ())}
</РезультатЗапроса>
<КодРезультата>10</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>При указании в элементе 'Тип места рождения' значения 'СТАНДАРТНОЕ' в наименовании элемента 'Регион рождения' должно присутствовать одно из перечисленных слов: 'ОБЛАСТЬ', 'КРАЙ', 'АССР', 'ССР', 'АО', 'РЕСПУБЛИКА'</Описание>
<РезультатЗапроса>
{
local:getResult(let $seq := ('ОБЛАСТЬ', 'КРАЙ', 'АССР', 'ССР', 'АО', 'РЕСПУБЛИКА') for $pb in $placeBirth return if ($pb/ТипМестаРождения = 'СТАНДАРТНОЕ') then if (not(local:notExistsOrEmpty($pb/РегионРождения))) then let $equals := for $s in $seq where contains(upper-case($pb/РегионРождения), $s) return $s return if (count($equals) > 0) then () else 
					let $fio := local:get-path($pb/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($pb/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($pb/РегионРождения),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else () else ())}
</РезультатЗапроса>
<КодРезультата>10</КодРезультата>
</Проверка>
(:<Проверка ID="7">
<Описание>В элементах Места рождения с типом 'СТАНДАРТНОЕ' допустимы только следующие символы и их сочетания: буквы русского алфавита, латинские буквы, арабские цифры, знаки '-', '(', ')'</Описание>
<РезультатЗапроса>
{
local:getResult(for $pb in $placeBirth return if ($pb/ТипМестаРождения = 'СТАНДАРТНОЕ') then for $c in $pb/child::* return if (matches($c, '^[а-яА-Яa-zA-Z0-9еЁ \-\(\)]*$')) then () else 
					let $fio := local:get-path($pb/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($pb/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($c),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>:)
(:<Проверка ID="8">
<Описание>В элементах Места рождения с типом 'ОСОБОЕ' допустимы только следующие символы и их сочетания: буквы русского алфавита, латинские буквы, арабские цифры, знаки '-', '/', '(', ')'</Описание>
<РезультатЗапроса>
{
local:getResult(for $pb in $placeBirth return if ($pb/ТипМестаРождения = 'ОСОБОЕ') then for $c in $pb/child::* return if (matches($c, '^[а-яА-Яa-zA-Z0-9еЁ \-/\(\)]*$')) then () else 
					let $fio := local:get-path($pb/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($pb/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($c),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>:)
<Проверка ID="9">
<Описание>Арабские цифры допускаются</Описание>
<РезультатЗапроса>
{
local:getResult(for $pb in $placeBirth for $c in $pb/child::* return if (matches($c, '[\d]+')) then 
					let $fio := local:get-path($pb/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($pb/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($c),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="10">
<Описание>Знак '/' допускается только для документа, в котором Тип места рождения = 'ОСОБОЕ'</Описание>
<РезультатЗапроса>
{
local:getResult(for $pb in $placeBirth for $c in $pb/child::* return if (matches($c, '[/]+')) then if ($pb/ТипМестаРождения = 'ОСОБОЕ') then () else 
					let $fio := local:get-path($pb/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($pb/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($c),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="11">
<Описание>Латинские буквы допускаются</Описание>
<РезультатЗапроса>
{
local:getResult(for $pb in $placeBirth for $c in $pb/child::* return if (matches($c, '[a-zA-Z]+')) then 
					let $fio := local:get-path($pb/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($pb/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($c),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="12">
<Описание>Знак '-' не может быть последним символом элемента</Описание>
<РезультатЗапроса>
{
local:getResult(for $pb in $placeBirth for $c in $pb/child::* return if (local:string-ends-with($c,'-')) then 
					let $fio := local:get-path($pb/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($pb/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($c),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="13">
<Описание>Знаки '-' не могут идти подряд или через пробел</Описание>
<РезультатЗапроса>
{
local:getResult(for $pb in $placeBirth for $c in $pb/child::* return if (contains($c, '--') or contains($c, '- -')) then 
					let $fio := local:get-path($pb/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($pb/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($c),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="14">
<Описание>Должен быть указан хотя бы один из элементов 'Город рождения', 'Район рождения', 'Регион рождения' и 'Страна рождения' при значении 'ОСОБОЕ' в элементе 'Тип места рождения'</Описание>
<РезультатЗапроса>
{
local:getResult(for $pb in $placeBirth return if ($pb/ТипМестаРождения = 'ОСОБОЕ') then if (local:notExistsOrEmpty($pb/ГородРождения) and local:notExistsOrEmpty($pb/РайонРождения) and local:notExistsOrEmpty($pb/РегионРождения) and local:notExistsOrEmpty($pb/СтранаРождения)) then 
					let $fio := local:get-path($pb/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($pb/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($pb),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else () else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="15">
<Описание>Если указаны все четыре элемента блока Места рождения и наименование страны отличается от 'СССР', 'РОССИЯ', 'РФ' или 'РОССИЙСКАЯ ФЕДЕРАЦИЯ', то следует вписать наименование страны в конец элемента Регион рождения, указав в элементе Тип места рождения значение 'ОСОБОЕ'</Описание>
<РезультатЗапроса>
{
local:getResult(for $pb in $placeBirth return if ($pb/ТипМестаРождения = 'СТАНДАРТНОЕ') then if (not(local:notExistsOrEmpty($pb/ГородРождения)) and not(local:notExistsOrEmpty($pb/РайонРождения)) and not(local:notExistsOrEmpty($pb/РегионРождения)) and not(local:notExistsOrEmpty($pb/СтранаРождения)) and not($pb/СтранаРождения = ('СССР', 'РОССИЯ', 'РФ', 'РОССИЙСКАЯ ФЕДЕРАЦИЯ'))) then 
					let $fio := local:get-path($pb/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($pb/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($pb),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="16">
<Описание>При заполнении блока Место рождения (за исключением нахождения в составе документа Сведения о смерти застрахованного лица) должны быть заполнены только три элемента из четырех (Город рождения, Район рождения, Регион рождения)</Описание>
<РезультатЗапроса>
{
local:getResult(for $pb in $placeBirth return if (count($pb/child::*[position() > 1]) <= 3) then () else 
					let $fio := local:get-path($pb/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($pb/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($pb),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="17">
<Описание>Если указаны все четыре элемента блока Места рождения и наименование страны 'СССР', 'РОССИЯ', 'РФ', 'РОССИЙСКАЯ ФЕДЕРАЦИЯ', то данное наименование нужно опустить</Описание>
<РезультатЗапроса>
{
local:getResult(for $pb in $placeBirth return if (not(local:notExistsOrEmpty($pb/ГородРождения)) and not(local:notExistsOrEmpty($pb/РайонРождения)) and not(local:notExistsOrEmpty($pb/РегионРождения)) and not(local:notExistsOrEmpty($pb/СтранаРождения)) and $pb/СтранаРождения = ('СССР', 'РОССИЯ', 'РФ', 'РОССИЙСКАЯ ФЕДЕРАЦИЯ')) then 
					let $fio := local:get-path($pb/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($pb/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($pb),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="18">
<Описание>Не допускается смешение в этих элементах букв русского и латинского алфавита, кроме латинских букв, образующих правильные римские числа (т.е. буквы I, V, X, L, C, D в правильных сочетаниях)</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $pb in $placeBirth
						for $c in $pb/child::*
							let $cond1 := matches($c, '^[a-zA-Z0-9\-«»,:№;/\.\(\)" ]*$')
							let $cond2 := matches($c, '^[А-Яа-яЁё0-9\-«»,:№;/\.\(\)" ]*$')
							let $seq := tokenize(normalize-space(replace($c, '[А-Яа-яЁё0-9 \-«»,:№;/\.\(\)"]', ' ')), '\s')
							let $cond3 := sum(for $i in $seq return if (local:isRomanDigit($i)) then () else 1) = 0
							let $seq2 := tokenize(normalize-space($c), '\s')
							let $cond4 := sum(for $i in $seq2 return if (local:isRomanDigitInWorld($i)) then 1 else ()) = 0
							return
								if ($cond1 or $cond2 or ($cond3 and $cond4)) then ()
								else 
								let $fio := local:get-path($pb/parent::*, $pathToFIOContainer)
								let $snils := local:get-path($pb/parent::*, $pathToSnilsContainer)
								return local:result(
								local:nodePosition($c),
								'',
								'СНИЛС, ФИО',
								concat($snils, ', ', local:getFIO($fio))
								)
				)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="19">
<Описание>Все поля Места рождения должны быть заполнены символами одного алфавита (русского или латинского)</Описание>
<РезультатЗапроса>
{
local:getResult(
					if (count($placeBirth) > 0) then 
						for $pb in $placeBirth
							return
								if (count($pb/child::*) > 0) then 
									let $cond :=
										sum(
											for $c in $pb/child::*[local-name(.) != "ТипМестаРождения"]
												let $nodeType := local:nodeType($c)
												return
													if ($nodeType > 0) then
														let $cond1 := 
															sum(
																for $c1 in $pb/child::*[local-name(.) != "ТипМестаРождения" and local-name(.) != local-name($c)] 
																	let $nodeType1 := local:nodeType($c1)
																	return 
																		if ($nodeType1 > 0 and $nodeType1 != $nodeType) then 1 else 0
															) = 0
														return
															if ($cond1) then 0 else 1
													else 0
										) = 0
									return
										if ($cond) then () 
										else 
										let $fio := local:get-path($pb/parent::*, $pathToFIOContainer)
										let $snils := local:get-path($pb/parent::*, $pathToSnilsContainer)
										return local:result(
										local:nodePosition($pb),
										'',
										'СНИЛС, ФИО',
										concat($snils, ', ', local:getFIO($fio))
										)
								else ()
					else ()
				)}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
</БлокПроверок>
