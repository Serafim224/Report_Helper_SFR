declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $regFeatures:=$root//ОсобенностиУчета;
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
<БлокПроверок ID="ВСЗЛ.ВК.1" name="Блок проверок Выработка календарная">
<Проверка ID="1">
<Описание>При отсутствии значения 'УИК104' элемента 'Основание ИС' блока 'Исчисляемый стаж' должен быть указан ненулевым хотя бы один из элементов 'Все месяцы', 'Все дни'</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (not(local:notExistsOrEmpty($ou/ИсчисляемыйСтаж/ВыработкаКалендарная))) then if (not(local:notExistsOrEmpty($ou/ИсчисляемыйСтаж)) and not(local:notExistsOrEmpty($ou/ИсчисляемыйСтаж/ОснованиеИС)) and ($ou/ИсчисляемыйСтаж/ОснованиеИС != 'УИК104')) then if ((local:numberNaN($ou/ИсчисляемыйСтаж/ВыработкаКалендарная/ВсеМесяцы) > 0 or local:numberNaN($ou/ИсчисляемыйСтаж/ВыработкаКалендарная/ВсеДни) > 0)) then ()
					else
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($ou/ИсчисляемыйСтаж),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>При значении 'УИК104' элемента 'Основание ИС' блока 'Исчисляемый стаж' должен быть указан ненулевым хотя бы один из элементов 'Все месяцы', 'Все дни'</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (not(local:notExistsOrEmpty($ou/ИсчисляемыйСтаж/ВыработкаКалендарная))) then if (not(local:notExistsOrEmpty($ou/ИсчисляемыйСтаж)) and not(local:notExistsOrEmpty($ou/ИсчисляемыйСтаж/ОснованиеИС)) and ($ou/ИсчисляемыйСтаж/ОснованиеИС = 'УИК104')) then if ((local:numberNaN($ou/ИсчисляемыйСтаж/ВыработкаКалендарная/ВсеМесяцы) > 0 or local:numberNaN($ou/ИсчисляемыйСтаж/ВыработкаКалендарная/ВсеДни) > 0)) then ()
					else
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($ou/ИсчисляемыйСтаж),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else () else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>В блоке 'Исчисляемый стаж' значение элемента 'Месяцы' или элемента 'Дни' может быть больше или равно нулю только в сочетании с одним из блоков Территориальные условия (при отсутствии элемента Доля ставки), Особые условия труда или при указании значения ЛЕПРО или УИК104 элемента Основание ИС в текущем блоке Исчисляемый стаж</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (not(local:notExistsOrEmpty($ou/ИсчисляемыйСтаж/ВыработкаКалендарная)) and ((local:numberNaN($ou/ИсчисляемыйСтаж/ВыработкаКалендарная/ВсеМесяцы) >= 0) or (local:numberNaN($ou/ИсчисляемыйСтаж/ВыработкаКалендарная/ВсеДни) >= 0)) ) then if ( (not(local:notExistsOrEmpty($ou/ИсчисляемыйСтаж/ОснованиеИС)) and $ou/ИсчисляемыйСтаж/ОснованиеИС = ('ЛЕПРО', 'УИК104')) or (not(local:notExistsOrEmpty($ou/ТерриториальныеУсловия)) and local:notExistsOrEmpty($ou/ТерриториальныеУсловия/Коэффициент)) or not(local:notExistsOrEmpty($ou/ОсобыеУсловияТруда)) ) then ()
					else
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($ou/ИсчисляемыйСтаж/ВыработкаКалендарная),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>В блоке 'Выслуга лет' значение элемента 'Месяцы' или элемента 'Дни' может быть больше или равно нулю только при значении элемента 'Основание ВЛ' равным '27-15' или 'ИТС'; при этом одновременно 'Месяцы' и 'Дни' не должны быть равны 0</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $ou in $regFeatures
						return if (not(local:notExistsOrEmpty($ou/ВыслугаЛет/ВыработкаКалендарная))) then
							if ((local:numberNaN($ou/ВыслугаЛет/ВыработкаКалендарная/ВсеМесяцы) >= 0) or
								(local:numberNaN($ou/ВыслугаЛет/ВыработкаКалендарная/ВсеДни) >= 0)) then
				                	if (not(local:notExistsOrEmpty($ou/ВыслугаЛет/ОснованиеВЛ)) and ($ou/ВыслугаЛет/ОснованиеВЛ = ('27-15', 'ИТС'))) then ()
				                	else
				                	let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
				                	let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
				                	return local:result(
				                	local:nodePosition($ou/ВыслугаЛет/ВыработкаКалендарная),
				                	'',
				                	'СНИЛС, ФИО',
				                	concat($snils, ', ', local:getFIO($fio))
				                	)
							else ()
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
