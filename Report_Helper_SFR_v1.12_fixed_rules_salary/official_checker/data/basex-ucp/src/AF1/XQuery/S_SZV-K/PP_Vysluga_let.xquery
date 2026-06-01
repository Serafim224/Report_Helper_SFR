declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $regFeatures:=$root//ОсобенностиУчета;
declare variable $seniority:=$root//ВыслугаЛет;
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
declare function local:ddmmyyyy-to-date($dateString as xs:string?) as xs:date?
{
if (empty($dateString)) then () else if (not(matches($dateString,'^\D*(\d{2})\D*(\d{2})\D*(\d{4})\D*$'))) then () else xs:date(replace($dateString,'^\D*(\d{2})\D*(\d{2})\D*(\d{4})\D*$','$3-$2-$1'))
};
declare function local:valueInSequence($value as xs:anyAtomicType?, $seq as xs:anyAtomicType*) as xs:boolean
{
$value = $seq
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
<БлокПроверок ID="ВСЗЛ.ВЛ.1" name="Блок проверок Выслуга лет">
<Проверка ID="2">
<Описание>Блок 'Выслуга лет' не может быть пустым: должно быть указано хотя бы 'Основание ВЛ'</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (exists($ou/ВыслугаЛет)) then if (count($ou/ВыслугаЛет/child::*) > 0) then () else
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition(if (not(local:notExistsOrEmpty($ou/ВыслугаЛет))) then $ou/ВыслугаЛет else $ou),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>Блок 'Выработка календарная' может присутствовать только для основания 27-15 или ИТС</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $ou in $regFeatures
						return if (not(local:notExistsOrEmpty($ou/ВыслугаЛет)) and not(local:notExistsOrEmpty($ou/ВыслугаЛет/ВыработкаКалендарная)) and
							(count($ou/ВыслугаЛет/ВыработкаКалендарная/child::*) > 0)) then
							if (not(local:notExistsOrEmpty($ou/ВыслугаЛет/ОснованиеВЛ)) and ($ou/ВыслугаЛет/ОснованиеВЛ = ('27-15', 'ИТС'))) then ()
							else 
							let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
							let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
							return local:result(
							local:nodePosition($ou/ВыслугаЛет),
							'',
							'СНИЛС, ФИО',
							concat($snils, ', ', local:getFIO($fio))
							)
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>Блок 'Выработка в часах' может быть заполнен только для оснований 27-ПД (часы), 27-ПДРК (часы), САМОЛЕТ, СПЕЦАВ, ИТСИСП, ЛЕТИСП, ИНСПЕКТ, ОПЫТИСП, ИСПКЛС1, ИТСМАВ, РЕАКТИВН, НОРМСП, 28-ПДРК (часы), ЗП80РК(часы), ЗП80ПД(часы)</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (not(local:notExistsOrEmpty($ou/ВыслугаЛет)) and not(local:notExistsOrEmpty($ou/ВыслугаЛет/ВыработкаВчасах)) and (count($ou/ВыслугаЛет/ВыработкаВчасах/child::*) > 0) and (local:numberNaN($ou/ВыслугаЛет/ВыработкаВчасах/Часы) > 0 or local:numberNaN($ou/ВыслугаЛет/ВыработкаВчасах/Минуты) > 0)) then if (not(local:notExistsOrEmpty($ou/ВыслугаЛет/ОснованиеВЛ)) and ($ou/ВыслугаЛет/ОснованиеВЛ = ('27-ПД','27-ПДРК','САМОЛЕТ','СПЕЦАВ','ИТСИСП','ЛЕТИСП','ИНСПЕКТ','ОПЫТИСП','ИСПКЛС1','ИТСМАВ','РЕАКТИВН','НОРМСП','28-ПДРК','ЗП80РК','ЗП80ПД'))) then () else 
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($ou/ВыслугаЛет),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>Значение элемента 'Доля ставки' для медицинских и педагогических работников (основания 27-СМ, 27-ГД, 27-СМХР, 27-ГДХР, 27-ПД, 28-ПДРК (часы), ЗП80РК(часы), ЗП80ПД(часы)) не должно превышать единицы</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (not(local:notExistsOrEmpty($ou/ВыслугаЛет)) and not(local:notExistsOrEmpty($ou/ВыслугаЛет/ОснованиеВЛ)) and ($ou/ВыслугаЛет/ОснованиеВЛ = ('27-СМ', '27-ГД', '27-СМХР', '27-ГДХР', '27-ПД', '28-ПДРК', 'ЗП80РК', 'ЗП80ПД'))) then if (not(local:notExistsOrEmpty($ou/ВыслугаЛет/ДоляСтавки))) then if($ou/ВыслугаЛет/ДоляСтавки <= 1) then () else 
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($ou/ВыслугаЛет),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else () else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>Значение элемента 'Доля ставки' может быть указано только для оснований 27-СМ, 27-ГД, 27-СМХР, 27-ГДХР, 27-ПД, 27-ПДРК, 28-ПДРК (часы), ЗП80РК(часы), ЗП80ПД(часы)</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (not(local:notExistsOrEmpty($ou/ВыслугаЛет)) and not(local:notExistsOrEmpty($ou/ВыслугаЛет/ДоляСтавки)) and $ou/ВыслугаЛет/ДоляСтавки > 0) then if (not(local:notExistsOrEmpty($ou/ВыслугаЛет/ОснованиеВЛ)) and ($ou/ВыслугаЛет/ОснованиеВЛ = ('27-СМ', '27-ГД', '27-СМХР', '27-ГДХР', '27-ПД', '27-ПДРК', '28-ПДРК', 'ЗП80РК', 'ЗП80ПД'))) then () else 
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($ou/ВыслугаЛет),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="7">
<Описание>Элемент Основание ВЛ блока Выслуга лет обязателен для заполнения</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (not(local:notExistsOrEmpty($ou/ВыслугаЛет))) then if (not(local:notExistsOrEmpty($ou/ВыслугаЛет/ОснованиеВЛ))) then () else 
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition(if (not(local:notExistsOrEmpty($ou/ВыслугаЛет))) then $ou/ВыслугаЛет else $ou),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					 else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="8">
<Описание>В блоке 'Выработка в часах' при значениях 28-ПД, 28-ПДРК, 27-ПД, 27-ПДРК, РЕАКТИВН и НОРМСП элемента 'Основание ВЛ' элемент 'Минуты' должен быть равен 0</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (not(local:notExistsOrEmpty($ou/ВыслугаЛет))) then if (not(local:notExistsOrEmpty($ou/ВыслугаЛет/ОснованиеВЛ)) and $ou/ВыслугаЛет/ОснованиеВЛ = ('28-ПД', '28-ПДРК', 'РЕАКТИВН', 'НОРМСП', '27-ПД', '27-ПДРК')) then if (local:notExistsOrEmpty($ou/ВыслугаЛет/ВыработкаВчасах) or local:notExistsOrEmpty($ou/ВыслугаЛет/ВыработкаВчасах/Минуты) or $ou/ВыслугаЛет/ВыработкаВчасах/Минуты = 0) then () else 
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($ou/ВыслугаЛет),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
