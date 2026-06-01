declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $regFeatures:=$root//ОсобенностиУчета;
declare variable $seniority:=$root//ИсчисляемыйСтаж;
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
let $result := if (not(exists($val)) or $val='') then local:result('0','','','') else number($val) return $result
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
<БлокПроверок ID="ВСЗЛ.ВЧ.1" name="Блок проверок Выработка в часах">
<Проверка ID="1">
<Описание>Должен быть ненулевым хотя бы один из элементов 'Часы', 'Минуты'</Описание>
<РезультатЗапроса>
{
local:getResult(for $s in $seniority return if (not(local:notExistsOrEmpty($s/ВыработкаВчасах))) then if ( (local:notExistsOrEmpty($s/ВыработкаВчасах/Часы) and local:notExistsOrEmpty($s/ВыработкаВчасах/Минуты)) or (not(local:notExistsOrEmpty($s/ВыработкаВчасах/Часы)) and not(local:notExistsOrEmpty($s/ВыработкаВчасах/Минуты)) and $s/ВыработкаВчасах/Часы = 0 and $s/ВыработкаВчасах/Минуты = 0) )
					then 
					let $fio := local:get-path($s/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($s/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($s/ВыработкаВчасах),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else () else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>В блоке 'Выслуга лет' при значениях РЕАКТИВН, НОРМСП, 28-ПД, 28-ПДРК, 27-ПД или 27-ПДРК элемента 'Основание ВЛ' значение элемента 'Часы' должно быть больше нуля, значение элемента 'Минуты' равно 0</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (not(local:notExistsOrEmpty($ou/ВыслугаЛет)) and not(local:notExistsOrEmpty($ou/ВыслугаЛет/ОснованиеВЛ)) and ($ou/ВыслугаЛет/ОснованиеВЛ = ('РЕАКТИВН','НОРМСП','28-ПД','28-ПДРК','27-ПД','27-ПДРК'))) then if (count($ou/ВыслугаЛет/ВыработкаВчасах/child::*) > 0) then if (local:numberNaN($ou/ВыслугаЛет/ВыработкаВчасах/Часы) > 0 and not(local:notExistsOrEmpty($ou/ВыслугаЛет/ВыработкаВчасах/Минуты)) and $ou/ВыслугаЛет/ВыработкаВчасах/Минуты = 0) then ()
					else
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($ou/ВыслугаЛет/ВыработкаВчасах),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					
					else () else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>В блоке 'Выслуга лет' при значениях элемента 'Основание ВЛ' САМОЛЕТ, СПЕЦАВ, ИТСИСП, ЛЕТИСП, ИНСПЕКТ, ОПЫТИСП, ИСПКЛС1, ИТСМАВ одновременно 'Час' и 'Минуты' не должны быть равны 0</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (not(local:notExistsOrEmpty($ou/ВыслугаЛет)) and not(local:notExistsOrEmpty($ou/ВыслугаЛет/ОснованиеВЛ)) and ($ou/ВыслугаЛет/ОснованиеВЛ = ('САМОЛЕТ','СПЕЦАВ','ИТСИСП','ЛЕТИСП','ИНСПЕКТ','ОПЫТИСП','ИСПКЛС1','ИТСМАВ'))) then if (not(local:notExistsOrEmpty($ou/ВыслугаЛет/ВыработкаВчасах)) and ((local:numberNaN($ou/ВыслугаЛет/ВыработкаВчасах/Часы) > 0) or (local:numberNaN($ou/ВыслугаЛет/ВыработкаВчасах/Минуты) > 0))) then ()
					else
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition(if (not(local:notExistsOrEmpty($ou/ВыслугаЛет/ВыработкаВчасах))) then $ou/ВыслугаЛет/ВыработкаВчасах else $ou/ВыслугаЛет),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>В блоке 'Исчисляемый стаж' блок 'Выработка в часах' может быть заполнен только в сочетании с блоком 'Особые условия труда' и значением ВОДОЛАЗ элемента 'Основание ИС' в текущем блоке 'Исчисляемый стаж'</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (not(local:notExistsOrEmpty($ou/ИсчисляемыйСтаж)) and not(local:notExistsOrEmpty($ou/ИсчисляемыйСтаж/ВыработкаВчасах)) and (count($ou/ИсчисляемыйСтаж/ВыработкаВчасах/child::*) > 0)) then if (not(local:notExistsOrEmpty($ou/ОсобыеУсловияТруда)) and not(local:notExistsOrEmpty($ou/ИсчисляемыйСтаж/ОснованиеИС)) and ($ou/ИсчисляемыйСтаж/ОснованиеИС = 'ВОДОЛАЗ')) then ()
					else
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($ou/ИсчисляемыйСтаж/ВыработкаВчасах),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
