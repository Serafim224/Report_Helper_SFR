declare default element namespace 'http://пф.рф/СЗВ-КОРР/2020-08-10';
declare namespace УТ = "http://пф.рф/УТ/2017-08-21";
declare namespace АФ = "http://пф.рф/АФ/2017-08-21";
declare namespace ВС = "http://пф.рф/ВС/типы/2017-10-23";
declare namespace ИС = "http://пф.рф/ВС/ИС/2020-08-10";
declare namespace РВ = "http://пф.рф/ВС/РВ/типы/2017-12-27";
declare namespace КВАФ = "http://пф.рф/АФ";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare variable $szv:=$root/СЗВ-КОРР;
declare variable $reportPeriodContainer:='СЗВ-КОРР';
declare variable $pathToReportPeriod:='КорректируемыйПериод/ОтчетныйПериод';
declare variable $pathToFIOContainer:='ЗЛ/ФИО';
declare variable $pathToSnilsContainer:='ЗЛ/СНИЛС';
declare function local:nodeIndex($nodes as node()*, $nodeToFind as node()) as xs:integer
{
for $seq in (1 to count($nodes))
					return $seq[$nodes[$seq] is $nodeToFind]
};
declare function local:nodePosition($node as node()?) as node()
{

				element {xs:QName("Результат")}
				{
					(:string-join(
							for $ancestor in $node/ancestor-or-self::*
							let $sibsOfSameName := $ancestor/preceding-sibling::*[name()=name($ancestor)]
							let $followingSibling := $ancestor/following-sibling::*[name()=name($ancestor)]
							return concat(name($ancestor),
								if (count($sibsOfSameName) = 0 and count($followingSibling) = 0) then '' else concat('[',count($sibsOfSameName) + 1,']')),
								'/'
						):)
					let $prefixes := ()
					let $prefixes := for $s in in-scope-prefixes($root) return insert-before($prefixes, 1, $s)
					let $ns := ()
					let $ns := for $p in $prefixes return insert-before($ns, 1, concat('Q{', namespace-uri-for-prefix($p, $root), '}'))
					return local:replacePathWithPrefixes(path($node), $ns, $prefixes)
				}
			
};
declare function local:result($path as xs:string, $expected as xs:anyAtomicType, $objectName as xs:string, $objectValue as xs:anyAtomicType) as node()
{

				if ($path = '0') then
					element {xs:QName("Результат")}
					{
						$path
					}
				else
					element {xs:QName("Результат")}
					{
						element {xs:QName("ПутьДоЭлемента")}
						{
							$path
						},
						element {xs:QName("ОжидаемоеЗначение")}
						{
							$expected
						},
						element {xs:QName("Объект")}
						{
							element {xs:QName("Наименование")}
							{
								$objectName
							},
							element {xs:QName("Значение")}
							{
								$objectValue
							}
						}
					}
			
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
declare function local:existsAndNotEmpty($element) as xs:boolean
{
exists($element) and not(local:isEmpty($element))
};
declare function local:numberNaN($val) as xs:double
{
let $result := if (not(exists($val)) or $val='') then local:result('0','','','') else number($val)
				return $result
};
declare function local:addDay($date as xs:date, $days as xs:integer) as xs:date
{
$date + xs:dayTimeDuration('P1D') * $days
};
declare function local:daysCount($years as xs:integer, $months as xs:integer, $days as xs:integer) as xs:integer
{
(($years * 12) + $months) * 29 + $days
};
declare function local:getMonthSequenceFromReportPeriod($code as xs:integer, $year as xs:integer) as xs:anyAtomicType*
{

				if ($year = 1996) then
					if ($code = 3) then (1, 2, 3, 4, 5, 6, 7, 8, 9)
					else if ($code = 4) then (10, 11, 12)
					else (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12)
				else
					if ($year >= 1997 and $year <= 2000) then
						if ($code = 2) then (1, 2, 3, 4, 5, 6)
						else if ($code = 4) then (7, 8, 9, 10, 11, 12)
						else (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12)
				else
					if ($year = 2001) then
						if ($code = 2) then (1, 2, 3, 4, 5, 6)
						else if ($code = 4) then (7, 8, 9, 10, 11, 12)
						else if ($code = 0) then (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12)
						else if ($code = 5) then (1, 2, 3)
						else if ($code = 6) then (4, 5, 6)
						else if ($code = 7) then (7, 8, 9)
						else if ($code = 8) then (10, 11, 12)
						else if ($code = 1) then (1, 2, 3, 4, 5, 6, 7, 8, 9)
						else if ($code = 3) then (4, 5, 6, 7, 8, 9)
						else (4, 5, 6, 7, 8, 9, 10, 11, 12)
				else
					if ($year >= 2002 and $year <= 2009) then
						(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12)
				else
					if ($year = 2010) then
						if ($code = 1) then (1, 2, 3, 4, 5, 6)
						else if ($code = 2) then (7, 8, 9, 10, 11, 12)
						else (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12)
				else
					if ($year >= 2011 and $year <= 2013) then
						if ($code = 1) then (1, 2, 3)
						else if ($code = 2) then (4, 5, 6)
						else if ($code = 3) then (7, 8, 9)
						else if ($code = 4) then (10, 11, 12)
						else (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12)
				else
					if ($year >= 2014 and $year <= 2016) then
						if ($code = 3) then (1, 2, 3)
						else if ($code = 6) then (4, 5, 6)
						else if ($code = 9) then (7, 8, 9)
						else if ($code = 0) then (10, 11, 12)
						else (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12)
					else
						(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12)
			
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
declare function local:dynamic-path($parent as node(), $path as xs:string) as item()*
{

				let $nextStep := local:substring-before-if-contains($path, '/')
				let $restOfSteps := substring-after($path, '/')
				for $child in ($parent/*[local:name-test(name(), $nextStep)], $parent/@*[local:name-test(name(), substring-after($nextStep, '@'))])
					return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
					else $child
			
};
declare function local:getFIO($fio) as xs:string
{

				concat($fio/УТ:Фамилия, ' ', $fio/УТ:Имя, if (local:isEmpty($fio/УТ:Отчество)) then '' else concat(' ', $fio/УТ:Отчество))
			
};
declare function local:replacePathWithPrefixes($path as xs:string?, $namespaces as xs:string*, $prefixes as xs:string*) as xs:string?
{

				if (count($namespaces) > 0)
				   then local:replacePathWithPrefixes(
				   		replace($path, local:escape-for-regex($namespaces[1]), if (local:all-whitespace($prefixes[1])) then '' else concat($prefixes[1], ':')),
				          $namespaces[position() > 1],
				          $prefixes[position() > 1])
				   else $path
			
};
declare function local:escape-for-regex($arg as xs:string?) as xs:string
{

				replace($arg, '(\.|\[|\]|\\|\||\-|\^|\$|\?|\*|\+|\{|\}|\(|\))','\\$1')
			
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
<БлокПроверок ID="ВСЗЛ.СТАЖ.1" name="Проверки блока Стажевый период">
<Проверка ID="3">
<Описание>Значение элемента 'Период. С' последующего блока 'СтажевыйПериод' может быть меньше либо равно значению элемента 'Период. По' предыдущего блока 'СтажевыйПериод', если в предыдущем или в последующем блоках в элементе 'СтажевыйПериод. ЛьготныйСтаж. ДопСведенияИС' указано хотя бы одно из значений 'ДОГОВОР', 'НЕОПЛДОГ' или 'НЕОПЛАВТ'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							let $idxSeq := for $stg in $s/СтажевыйПериод where count($stg//ИС:ДопСведенияИС) > 0 and $stg//ИС:ДопСведенияИС[. = ('ДОГОВОР', 'НЕОПЛДОГ', 'НЕОПЛАВТ')] return local:nodeIndex($s/СтажевыйПериод, $stg)
							for $stg in $s/СтажевыйПериод
								let $pos := local:nodeIndex($s/СтажевыйПериод, $stg)
								return if ($pos != -1) then
									if ($pos = $idxSeq or ($pos - 1) = $idxSeq) then
										if ($stg/ИС:Период/УТ:С <= $s/СтажевыйПериод[$pos - 1]/ИС:Период/УТ:По) then
											let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
											let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
											let $restOfSteps := substring-after($pathToSnilsContainer, '/')
											let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
															return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
															else $child
											let $value := concat('У ЗЛ Период.По предыдущего блока = ', $s/СтажевыйПериод[$pos - 1]/ИС:Период/УТ:По, ', Период. С последующего блока = ', $stg/ИС:Период/УТ:С)
											return local:result(
												local:nodePosition($stg/ИС:Период/УТ:С),
												$value,
												'СНИЛС, ФИО',
												concat($snils, ', ', local:getFIO($fio))
											)
										else ()
									else ()
								else ()
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>10</КодРезультата>
</Проверка>
<Проверка ID="8">
<Описание>В блоке 'СтажевыйПериод' со значением 'ДОГОВОР', 'НЕОПЛДОГ', 'НЕОПЛАВТ' элемента 'СтажевыйПериод. ЛьготныйСтаж. ДопСведенияИС' должны отсутствовать все составляющие блока 'ЛьготныйСтаж', кроме элемента 'ДопСведенияИС' со значением 'ДОГОВОР', 'НЕОПЛДОГ', 'НЕОПЛАВТ' и кода основания территориальных условий труда 'РКС', 'МКС', 'Ч31', 'Ч33', 'Ч34', 'Ч35', 'Ч36', 'РКСМ', 'МКСР', 'СЕЛО' (в случае их указания)</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							let $stgSeq := for $stg in $s/СтажевыйПериод where count($stg//ИС:ДопСведенияИС) > 0 and $stg//ИС:ДопСведенияИС[. = ('ДОГОВОР', 'НЕОПЛДОГ', 'НЕОПЛАВТ')] return $stg
							return if (count($stgSeq) > 0) then
								for $stg in $stgSeq/ИС:ЛьготныйСтаж
									return if (count($stg/child::*) = 1 and local-name($stg/child::*[1]) = 'ДопСведенияИС') then ()
									else if (count($stg/child::*) = 2 and not(local:notExistsOrEmpty($stg/ИС:ТУ)) and $stg/ИС:ТУ/ИС:Основание = ('РКС', 'МКС', 'Ч31', 'Ч33', 'Ч34', 'Ч35', 'Ч36', 'РКСМ', 'МКСР', 'СЕЛО')) then ()
									else
										let $fio := local:dynamic-path($stg/parent::*/parent::*, $pathToFIOContainer)
										let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
										let $restOfSteps := substring-after($pathToSnilsContainer, '/')
										let $snils := for $child in ($stg/parent::*/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
														return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
														else $child
										return local:result(
											local:nodePosition($stg),
											'',
											'СНИЛС, ФИО',
											concat($snils, ', ', local:getFIO($fio))
										)
							else ()
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="9">
<Описание>Для стажевых периодов начиная с 01.01.2010 сумма значений элементов 'ТУ. Коэффициент' по всем блокам 'ЛьготныйСтаж', относящимся к одному блоку 'СтажевыйПериод ', не должна превышать 1 (единицу)</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод where $stg/ИС:Период/УТ:С >= xs:date('2010-01-01') 
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									let $summTU := sum(for $l in $stg/ИС:ЛьготныйСтаж
														return if (local:notExistsOrEmpty($l/ИС:ТУ)) then 0
														else local:numberNaN($l/ИС:ТУ/ИС:Коэффициент)
													)
									return if ($summTU <= 1) then ()
									else
										let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
										let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
										let $restOfSteps := substring-after($pathToSnilsContainer, '/')
										let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
														return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
														else $child
										let $value := concat('Должно быть: Сумма ТУ.Коэффициент ≤ 1; у ЗЛ Сумма ТУ.Коэффициент = ', $summTU)
										return local:result(
											local:nodePosition($stg),
											$value,
											'СНИЛС, ФИО',
											concat($snils, ', ', local:getFIO($fio))
										)
								else ()
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="10">
<Описание>Если в одном блоке 'СтажевыйПериод. ЛьготныйСтаж' указаны блок 'ТУ' и блок 'ИС. ВыработкаКалендарная', то во всех остальных блоках 'ЛьготныйСтаж' этого же блока 'СтажевыйПериод' при указании блока 'ТУ' должен быть указан блок 'ИС. ВыработкаКалендарная'. При этом суммарное фактически отработанное время, определяемое блоками 'ИС. ВыработкаКалендарная' по всем блокам 'ЛьготныйСтаж', в которых указан блок 'ТУ', не должно превышать период, определяемый элементами 'СтажевыйПериод. Период. С' и 'СтажевыйПериод. Период. По'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								let $db := xs:date($stg/ИС:Период/УТ:С)
								let $de := xs:date(local:addDay($stg/ИС:Период/УТ:По,1))
								let $stgCountDays := days-from-duration($de - $db)
								return if (count($stg/ИС:ЛьготныйСтаж) > 0 and
									count($stg/ИС:ЛьготныйСтаж[not(local:notExistsOrEmpty(ИС:ТУ)) and not(local:notExistsOrEmpty(ИС:ИС/ВС:ВыработкаКалендарная))]) > 0) then
									let $tm := sum($stg/ИС:ЛьготныйСтаж[not(local:notExistsOrEmpty(ИС:ТУ)) and
											not(local:notExistsOrEmpty(ИС:ИС/ВС:ВыработкаКалендарная))]/ИС:ИС/ВС:ВыработкаКалендарная/ВС:ВсеМесяцы)
									let $td := sum($stg/ИС:ЛьготныйСтаж[not(local:notExistsOrEmpty(ИС:ТУ)) and
											not(local:notExistsOrEmpty(ИС:ИС/ВС:ВыработкаКалендарная))]/ИС:ИС/ВС:ВыработкаКалендарная/ВС:ВсеДни)
									let $countDays := local:daysCount(0, xs:integer($tm), xs:integer($td))
									for $l in $stg/ИС:ЛьготныйСтаж
										return if (not(local:notExistsOrEmpty($l/ИС:ТУ))) then
											if (not(local:notExistsOrEmpty($l/ИС:ИС/ВС:ВыработкаКалендарная)) and $countDays <= $stgCountDays) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												let $value := concat('Должно быть: ИС.ВыработкаКалендарная ≤ ("СтажевыйПериод.Период.По" - "СтажевыйПериод.Период.С"); у ЗЛ ИС.ВыработкаКалендарная = ', $countDays,
													', "СтажевыйПериод.Период.По" = ', $stg/ИС:Период/УТ:По, ', "СтажевыйПериод.Период.С" = ', $stg/ИС:Период/УТ:С)
												return local:result(
													local:nodePosition($l),
													$value,
													'СНИЛС, ФИО',
													concat($snils, ', ', local:getFIO($fio))
												)
										else ()
								else ()
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="11">
<Описание>Не допускается совпадение значений элементов 'Основание' в блоках 'ТУ', входящих в состав разных блоков 'ЛьготныйСтаж', относящихся к одному периоду работы</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									if (count($stg/ИС:ЛьготныйСтаж/ИС:ТУ/ИС:Основание) = count(distinct-values($stg/ИС:ЛьготныйСтаж/ИС:ТУ/ИС:Основание))) then ()
									else
										let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
										let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
										let $restOfSteps := substring-after($pathToSnilsContainer, '/')
										let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
														return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
														else $child
										return local:result(
											local:nodePosition($stg),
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
<Проверка ID="12">
<Описание>Не допускается одновременное совпадение значений элементов 'СтажевыйПериод. ЛьготныйСтаж. ОУТ. Основание', входящих в состав разных блоков 'ЛьготныйСтаж', относящихся к одному периоду работы</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									if (count($stg/ИС:ЛьготныйСтаж/ИС:ОУТ/ИС:Код) = count(distinct-values($stg/ИС:ЛьготныйСтаж/ИС:ОУТ/ИС:Код))) then ()
									else
										let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
										let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
										let $restOfSteps := substring-after($pathToSnilsContainer, '/')
										let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
														return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
														else $child
										return local:result(
											local:nodePosition($stg),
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
<Проверка ID="13">
<Описание>Не допускается одновременное совпадение значений элементов 'СтажевыйПериод. ЛьготныйСтаж. ВЛ. Основание', входящих в состав разных блоков 'ЛьготныйСтаж', относящихся к одному периоду работы</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									if (count($stg/ИС:ЛьготныйСтаж/ИС:ВЛ/ИС:Основание) = count(distinct-values($stg/ИС:ЛьготныйСтаж/ИС:ВЛ/ИС:Основание))) then ()
									else
										let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
										let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
										let $restOfSteps := substring-after($pathToSnilsContainer, '/')
										let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
														return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
														else $child
										return local:result(
											local:nodePosition($stg),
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
<Проверка ID="14">
<Описание>Если блоков 'СтажевыйПериод. ЛьготныйСтаж' больше одного и в первом блоке 'ЛьготныйСтаж' элемент 'ОУТ. Код' имеет значение 27-1, ЗП12А, 27-2, ЗП12Б, 27-9, 27-6 или 27-4 и при этом элемент 'ИС. Основание' отсутствует, то в следующих блоках 'ЛьготныйСтаж' значение 'ОУТ. Код' должно быть 27-1, ЗП12А, 27-2 или ЗП12Б. Правило не применяется, если в первом блоке 'ЛьготныйСтаж' элемент 'ОУТ. Код' имеет значение 27-2 или ЗП12Б, 'ТУ.Основание' равно Ч31, Ч33, Ч34, Ч35, Ч36 или СЕЛО и 'ОУТ.ПозицияСписка' равно 23307000-17541</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 1) then
									let $cond1:= if (not(local:notExistsOrEmpty($stg/ИС:ЛьготныйСтаж[1]/ИС:ОУТ)) and
										$stg/ИС:ЛьготныйСтаж[1]/ИС:ОУТ/ИС:Код = ('27-1', 'ЗП12А', '27-2', 'ЗП12Б', '27-9','27-6','27-4')) then true() else false()
									let $cond2 := if (local:notExistsOrEmpty($stg/ИС:ЛьготныйСтаж[1]/ИС:ИС/ИС:Основание)) then true() else false()
									let $cond3 := if (not(local:notExistsOrEmpty($stg/ИС:ЛьготныйСтаж[1]/ИС:ОУТ)) and $stg/ИС:ЛьготныйСтаж[1]/ИС:ОУТ/ИС:Код = ('27-2', 'ЗП12Б') and
										not(local:notExistsOrEmpty($stg/ИС:ЛьготныйСтаж[1]/ИС:ОУТ/ИС:ПозицияСписка)) and $stg/ИС:ЛьготныйСтаж[1]/ИС:ОУТ/ИС:ПозицияСписка = '23307000-17541' and
										not(local:notExistsOrEmpty($stg/ИС:ЛьготныйСтаж[1]/ИС:ТУ)) and $stg/ИС:ЛьготныйСтаж[1]/ИС:ТУ/ИС:Основание = ('Ч31', 'Ч33', 'Ч34', 'Ч35', 'Ч36', 'СЕЛО')) then false() else true()
									return if ($cond1 and $cond2 and $cond3) then
										for $l in $stg/ИС:ЛьготныйСтаж[position() > 1]
										return if (not(local:notExistsOrEmpty($l/ИС:ОУТ)) and $l/ИС:ОУТ/ИС:Код = ('27-1','27-2','ЗП12А','ЗП12Б')) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($l),
													'',
													'СНИЛС, ФИО',
													concat($snils, ', ', local:getFIO($fio))
												)
									else ()
								else ()
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="15">
<Описание>Если блоков 'СтажевыйПериод. ЛьготныйСтаж' больше одного и в первом блоке 'ЛьготныйСтаж' элемент 'ОУТ. Код' имеет значение 27-ОС и при этом 'ИС. Основание' отсутствует, то в следующих блоках 'ЛьготныйСтаж' без блока 'ТУ' или с значением 'ТУ.Основание' отличным от СЕЛО, значение 'ОУТ. Код' должно быть 27-1, 27-2 или 27-7</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
					where count($s/СтажевыйПериод) > 0						
						for $stg in $s/СтажевыйПериод
						where count($stg/ИС:ЛьготныйСтаж) > 1							
							let $cond1 := if (not(local:notExistsOrEmpty($stg/ИС:ЛьготныйСтаж[1]/ИС:ОУТ)) and $stg/ИС:ЛьготныйСтаж[1]/ИС:ОУТ/ИС:Код = ('27-ОС')) then true() else false()
							let $cond2 := if (local:notExistsOrEmpty($stg/ИС:ЛьготныйСтаж[1]/ИС:ИС/ИС:Основание)) then true() else false()
							return if ($cond1 and $cond2) then
								for $l in $stg/ИС:ЛьготныйСтаж[position() > 1]
								where local:notExistsOrEmpty($l/ИС:ТУ) or $l/ИС:ТУ/ИС:Основание != 'СЕЛО' 
									return if (not(local:notExistsOrEmpty($l/ИС:ОУТ)) and $l/ИС:ОУТ/ИС:Код = ('27-1','27-2','27-7')) then ()
									else
										let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
										let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
										let $restOfSteps := substring-after($pathToSnilsContainer, '/')
										let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
														return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
														else $child
										return local:result(
											local:nodePosition($l),
											'',
											'СНИЛС, ФИО',
											concat($snils, ', ', local:getFIO($fio))
										)
							else ()													
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="16">
<Описание>Если блоков 'СтажевыйПериод. ЛьготныйСтаж' больше одного и в первом блоке 'ЛьготныйСтаж' значение 'ОУТ. Код' отсутствует и при этом 'ИС. Основание' имеет значение УИК104, то в следующих блоках 'ЛьготныйСтаж' без блока 'ТУ' или с значением 'ТУ.Основание' отличным от СЕЛО, элемент 'ОУТ. Код' должен принимать значение 27-1, 27-2 или 27-7</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
					where count($s/СтажевыйПериод) > 0						
						for $stg in $s/СтажевыйПериод
						where count($stg/ИС:ЛьготныйСтаж) > 1							
							let $cond1:= if (local:notExistsOrEmpty($stg/ИС:ЛьготныйСтаж[1]/ИС:ОУТ)) then true() else false()
							let $cond2 := if (not(local:notExistsOrEmpty($stg/ИС:ЛьготныйСтаж[1]/ИС:ИС/ИС:Основание)) and $stg/ИС:ЛьготныйСтаж[1]/ИС:ИС/ИС:Основание = 'УИК104') then true() else false()
							return if ($cond1 and $cond2) then
								for $l in $stg/ИС:ЛьготныйСтаж[position() > 1]
								where local:notExistsOrEmpty($l/ИС:ТУ) or $l/ИС:ТУ/ИС:Основание != 'СЕЛО'
									return if (not(local:notExistsOrEmpty($l/ИС:ОУТ)) and $l/ИС:ОУТ/ИС:Код = ('27-1','27-2','27-7')) then ()
									else
										let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
										let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
										let $restOfSteps := substring-after($pathToSnilsContainer, '/')
										let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
														return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
														else $child
										return local:result(
											local:nodePosition($l),
											'',
											'СНИЛС, ФИО',
											concat($snils, ', ', local:getFIO($fio))
										)
							else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="17">
<Описание>Если блоков 'СтажевыйПериод. ЛьготныйСтаж' больше одного и в первом блоке 'ЛьготныйСтаж' значение 'ОУТ. Код' отсутствует и при этом 'ИС. Основание' имеет значение СЕЗОН, то в следующих блоках 'ЛьготныйСтаж' без блока 'ТУ' или с значением 'ТУ.Основание' отличным от СЕЛО, элемент 'ОУТ. Код' должен принимать значение 27-1, 27-2, 27-6, 27-7 или 27-9</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
					where count($s/СтажевыйПериод) > 0
						for $stg in $s/СтажевыйПериод
						where count($stg/ИС:ЛьготныйСтаж) > 1
							let $cond1:= if (local:notExistsOrEmpty($stg/ИС:ЛьготныйСтаж[1]/ИС:ОУТ)) then true() else false()
							let $cond2 := if (not(local:notExistsOrEmpty($stg/ИС:ЛьготныйСтаж[1]/ИС:ИС/ИС:Основание)) and $stg/ИС:ЛьготныйСтаж[1]/ИС:ИС/ИС:Основание = 'СЕЗОН') then true() else false()
							return if ($cond1 and $cond2) then
								for $l in $stg/ИС:ЛьготныйСтаж[position() > 1]
								where local:notExistsOrEmpty($l/ИС:ТУ) or $l/ИС:ТУ/ИС:Основание != 'СЕЛО'
									return if (not(local:notExistsOrEmpty($l/ИС:ОУТ)) and $l/ИС:ОУТ/ИС:Код = ('27-1','27-2','27-6','27-7','27-9')) then ()
									else
										let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
										let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
										let $restOfSteps := substring-after($pathToSnilsContainer, '/')
										let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
														return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
														else $child
										return local:result(
											local:nodePosition($l),
											'',
											'СНИЛС, ФИО',
											concat($snils, ', ', local:getFIO($fio))
										)
							else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="18">
<Описание>Если блоков 'СтажевыйПериод. ЛьготныйСтаж' больше одного и в первом блоке 'ЛьготныйСтаж' элемент 'ВЛ. Основание' имеет значение ЛЕТИСП, САМОЛЕТ, СПЕЦАВ, ОПЫТИСП, ИСПКЛС1 или ИТСМАВ, то в следующих блоках 'ЛьготныйСтаж' значение элемента 'ВЛ. Основание' должно быть ЛЕТИСП, САМОЛЕТ, СПЕЦАВ, ОПЫТИСП, ИСПКЛС1 или ИТСМАВ либо элемент 'ВЛ. Основание' должен отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 1) then
									if ($stg/ИС:ЛьготныйСтаж[1]/ИС:ВЛ/ИС:Основание and
										($stg/ИС:ЛьготныйСтаж[1]/ИС:ВЛ/ИС:Основание = ('ЛЕТИСП','САМОЛЕТ','СПЕЦАВ','ОПЫТИСП','ИСПКЛС1','ИТСМАВ'))) then
										for $l in $stg/ИС:ЛьготныйСтаж[position() > 1]
											return if (local:notExistsOrEmpty($l/ИС:ВЛ/ИС:Основание) or ($l/ИС:ВЛ/ИС:Основание and $l/ИС:ВЛ/ИС:Основание = ('ЛЕТИСП','САМОЛЕТ','СПЕЦАВ','ОПЫТИСП','ИСПКЛС1','ИТСМАВ'))) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($l),
													'',
													'СНИЛС, ФИО',
													concat($snils, ', ', local:getFIO($fio))
												)
									else ()
								else ()
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="19">
<Описание>Если блоков 'СтажевыйПериод. ЛьготныйСтаж' больше одного и в первом блоке 'ЛьготныйСтаж' элемент 'ВЛ. Основание' имеет значение НОРМАПР, РЕАКТИВН или НОРМСП, то в следующих блоках 'ЛьготныйСтаж' значение элемента 'ВЛ. Основание' должно быть НОРМАПР, РЕАКТИВН или НОРМСП либо элемент 'ВЛ. Основание' должен отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 1) then
									if (not(local:notExistsOrEmpty($stg/ИС:ЛьготныйСтаж[1]/ИС:ВЛ/ИС:Основание)) and
										$stg/ИС:ЛьготныйСтаж[1]/ИС:ВЛ/ИС:Основание = ('НОРМАПР','РЕАКТИВН','НОРМСП')) then
										for $l in $stg/ИС:ЛьготныйСтаж[position() > 1]
											return if (local:notExistsOrEmpty($l/ИС:ВЛ/ИС:Основание) or (not(local:notExistsOrEmpty($l/ИС:ВЛ/ИС:Основание)) and $l/ИС:ВЛ/ИС:Основание = ('НОРМАПР','РЕАКТИВН','НОРМСП'))) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($l),
													'',
													'СНИЛС, ФИО',
													concat($snils, ', ', local:getFIO($fio))
												)
									else ()
								else ()
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="20">
<Описание>Если блоков 'СтажевыйПериод. ЛьготныйСтаж' больше одного и в первом блоке 'ЛьготныйСтаж' элемент 'ВЛ. Основание' имеет значение 28-СМ, 28-ГД, 28-СМХР, 28-ГДХР, 27-СМ, 27-ГД, 27-СМХР или 27-ГДХР, то в следующих блоках 'ЛьготныйСтаж' значение элемента 'ВЛ. Основание' должно быть 28-СМ, 28-ГД, 28-СМХР, 28-ГДХР, 27-СМ, 27-ГД, 27-СМХР или 27-ГДХР либо элемент 'ВЛ. Основание' должен отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 1) then
									if (not(local:notExistsOrEmpty($stg/ИС:ЛьготныйСтаж[1]/ИС:ВЛ/ИС:Основание)) and
										$stg/ИС:ЛьготныйСтаж[1]/ИС:ВЛ/ИС:Основание = ('28-СМ', '28-ГД', '28-СМХР', '28-ГДХР', '27-СМ', '27-ГД', '27-СМХР', '27-ГДХР')) then
										for $l in $stg/ИС:ЛьготныйСтаж[position() > 1]
											return if (local:notExistsOrEmpty($l/ИС:ВЛ/ИС:Основание) or (not(local:notExistsOrEmpty($l/ИС:ВЛ/ИС:Основание)) and $l/ИС:ВЛ/ИС:Основание = ('28-СМ', '28-ГД', '28-СМХР', '28-ГДХР', '27-СМ', '27-ГД', '27-СМХР', '27-ГДХР'))) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($l),
													'',
													'СНИЛС, ФИО',
													concat($snils, ', ', local:getFIO($fio))
												)
									else ()
								else ()
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="21">
<Описание>Если элемент 'ЛьготныйСтаж. ДопСведенияИС' блока 'СтажевыйПериод' содержит значение ДОГОВОР, НЕОПЛДОГ или НЕОПЛАВТ, то такой блок 'СтажевыйПериод' должен быть расположен до первого блока 'СтажевыйПериод' без значений ДОГОВОР, НЕОПЛДОГ, НЕОПЛАВТ элемента 'ЛьготныйСтаж. ДопСведенияИС' в порядке возрастания значений элемента Дата начала периода (равенство значений элемента Дата начала периода в соседних блоках разрешается)</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							let $seqWith := for $stg in $s/СтажевыйПериод where $stg//ИС:ДопСведенияИС[. = ('ДОГОВОР', 'НЕОПЛДОГ', 'НЕОПЛАВТ')] return local:nodeIndex($s/СтажевыйПериод, $stg)
							let $seqWithout := for $stg in $s/СтажевыйПериод where count($stg//ИС:ДопСведенияИС) = 0 or $stg//ИС:ДопСведенияИС[not(. = ('ДОГОВОР', 'НЕОПЛДОГ', 'НЕОПЛАВТ'))] return local:nodeIndex($s/СтажевыйПериод, $stg)
							let $idxWith := if (count($seqWith) > 0) then $seqWith[last()] else 0
							let $idxWithout := if (count($seqWithout) > 0) then $seqWithout[1] else 0
							return if ($idxWith > 0) then
								if ($idxWithout = 0 or $idxWith < $idxWithout) then
									let $stgSeq := $s/СтажевыйПериод[position() <= $idxWith]
									for $stg in $stgSeq
										let $p := local:nodeIndex($stgSeq, $stg)
										return if ($p != local:nodeIndex($stgSeq, $stgSeq[last()])) then
											if ($stg/ИС:Период/УТ:С <= $stgSeq[$p + 1]/ИС:Период/УТ:С) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($stg/ИС:Период/УТ:С),
													'',
													'СНИЛС, ФИО',
													concat($snils, ', ', local:getFIO($fio))
												)
										else ()
								else
									if ($idxWith < $idxWithout) then ()
									else
										let $fio := local:dynamic-path($s/СтажевыйПериод[$idxWith]/parent::*, $pathToFIOContainer)
										let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
										let $restOfSteps := substring-after($pathToSnilsContainer, '/')
										let $snils := for $child in ($s/СтажевыйПериод[$idxWith]/parent::*/*[local:name-test(name(), $nextStep)], $s/СтажевыйПериод[$idxWith]/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
														return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
														else $child
										return local:result(
											local:nodePosition($s/СтажевыйПериод[$idxWith]),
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
<Проверка ID="23">
<Описание>Дата начала периода работы не должна быть позже даты окончания периода работы</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if ($stg/ИС:Период/УТ:С <= $stg/ИС:Период/УТ:По) then ()
								else
									let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
									let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
									let $restOfSteps := substring-after($pathToSnilsContainer, '/')
									let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
													return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
													else $child
									return local:result(
										local:nodePosition($stg),
										'',
										'СНИЛС, ФИО',
										concat($snils, ', ', local:getFIO($fio))
									)
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="24">
<Описание>Если элемент 'ЛьготныйСтаж. ДопСведенияИС' принимает значение ВОЕНСЛ, то дата начала стажевого периода должна быть не раньше 24.02.2022</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									for $l in $stg/ИС:ЛьготныйСтаж
										return if (not(local:notExistsOrEmpty($l/ИС:ДопСведенияИС)) and
											$l/ИС:ДопСведенияИС = 'ВОЕНСЛ') then
											if ($stg/ИС:Период/УТ:С >= xs:date('2022-02-24')) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($l),
													'',
													'СНИЛС, ФИО',
													concat($snils, ', ', local:getFIO($fio))
												)
										else ()
								else ()
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
