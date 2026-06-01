declare default element namespace 'http://пф.рф/ВС/СЗВ-ИСХ/2018-11-20';
declare namespace УТ = "http://пф.рф/УТ/2017-08-21";
declare namespace АФ = "http://пф.рф/АФ/2017-08-21";
declare namespace ВС = "http://пф.рф/ВС/типы/2017-10-23";
declare namespace ИС = "http://пф.рф/ВС/ИС/типы/2018-11-20";
declare namespace РВ = "http://пф.рф/ВС/РВ/типы/2017-12-27";
declare namespace КВАФ = "http://пф.рф/АФ";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare variable $szv:=$root/СЗВ-ИСХ;
declare variable $hours:=$szv//ВС:ВыработкаВчасах;
declare variable $pathToFIOContainer:='ФИО';
declare variable $pathToSnilsContainer:='СНИЛС';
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
declare function local:getFIO($fio) as xs:string
{

				concat($fio/УТ:Фамилия, ' ', $fio/УТ:Имя, if (local:isEmpty($fio/УТ:Отчество)) then '' else concat(' ', $fio/УТ:Отчество))
			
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
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
<БлокПроверок ID="ВСЗЛ.ВЧ.1" name="Блок проверок Выработка в часах">
<Проверка ID="1">
<Описание>В блоке 'ВыработкаВчасах' должен быть ненулевым хотя бы один из элементов 'Часы', 'Минуты'</Описание>
<РезультатЗапроса>
{
local:getResult(
					if (count($hours) > 0) then
						for $h in $hours
							return if (local:numberNaN($h/ВС:Часы) != 0 or local:numberNaN($h/ВС:Минуты) != 0) then ()
							else
								let $fio := local:dynamic-path($h/ancestor::*[СтажевыйПериод], $pathToFIOContainer)
								let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
								let $restOfSteps := substring-after($pathToSnilsContainer, '/')
								let $snils := for $child in ($h/ancestor::*[СтажевыйПериод]/*[local:name-test(name(), $nextStep)], $h/ancestor::*[СтажевыйПериод]/@*[local:name-test(name(), substring-after($nextStep, '@'))])
												return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
												else $child
								return local:result(
									local:nodePosition($h),
									'',
									'СНИЛС, ФИО',
									concat($snils, ', ', local:getFIO($fio))
								)
					else ()
				)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>При значениях РЕАКТИВН, НОРМСП, ЗП80ПД, ЗП80РК, 28-ПД, 28-ПДРК, 27-ПД или 27-ПДРК элемента 'ЛьготныйСтаж. ВЛ. Основание', значение элемента 'ЛьготныйСтаж. ВЛ. ВыработкаВчасах. Часы' (при наличии блока 'ВыработкаВчасах') должно быть больше нуля, значение элемента 'ЛьготныйСтаж. ВЛ. ВыработкаВчасах. Минуты' равно 0</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $values := ('РЕАКТИВН', 'НОРМСП', 'ЗП80ПД', 'ЗП80РК', '28-ПД', '28-ПДРК', '27-ПД', '27-ПДРК')
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ВЛ) > 0) then
									for $vl in $stg/ИС:ЛьготныйСтаж/ИС:ВЛ
										return if (not(local:notExistsOrEmpty($vl/ИС:Основание)) and $vl/ИС:Основание = $values and not(local:notExistsOrEmpty($vl/ВС:ВыработкаВчасах))) then
											if (local:numberNaN($vl/ВС:ВыработкаВчасах/ВС:Часы) > 0 and local:numberNaN($vl/ВС:ВыработкаВчасах/ВС:Минуты) = 0) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												let $value := concat('Должно быть: Часы > 0, Минуты = 0; у ЗЛ Часы = ',
													local:numberNaN($vl/ВС:ВыработкаВчасах/ВС:Часы), ', Минуты = ', local:numberNaN($vl/ВС:ВыработкаВчасах/ВС:Минуты))
												return local:result(
													local:nodePosition($vl/ВС:ВыработкаВчасах),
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
<Проверка ID="3">
<Описание>Блок 'ЛьготныйСтаж. ИС. ВыработкаВчасах' может быть заполнен только в сочетании с блоком 'ЛьготныйСтаж. ОУТ' и значением ВОДОЛАЗ элемента 'Основание' в текущем блоке 'ИС'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ИС) > 0) then
									for $is in $stg/ИС:ЛьготныйСтаж/ИС:ИС
										return if (not(local:notExistsOrEmpty($is/ВС:ВыработкаВчасах))) then
											if (not(local:notExistsOrEmpty($is/parent::*/ИС:ОУТ)) and not(local:notExistsOrEmpty($is/ИС:Основание)) and $is/ИС:Основание = 'ВОДОЛАЗ') then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($is/ВС:ВыработкаВчасах),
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
<Проверка ID="4">
<Описание>При значениях элемента 'ЛьготныйСтаж. ВЛ. Основание' САМОЛЕТ, СПЕЦАВ, ИТСИСП, ЛЕТИСП, ИНСПЕКТ, ОПЫТИСП, ИСПКЛС1, ИТСМАВ, значение элементов 'ЛьготныйСтаж. ВЛ. ВыработкаВчасах. Час' и 'ЛьготныйСтаж. ВЛ. ВыработкаВчасах. Минуты' одновременно не должны быть равны 0</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $values := ('САМОЛЕТ', 'СПЕЦАВ', 'ИТСИСП', 'ЛЕТИСП', 'ИНСПЕКТ', 'ОПЫТИСП', 'ИСПКЛС1', 'ИТСМАВ')
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ВЛ) > 0) then
									for $vl in $stg/ИС:ЛьготныйСтаж/ИС:ВЛ
										return if (not(local:notExistsOrEmpty($vl/ИС:Основание)) and $vl/ИС:Основание = $values and not(local:notExistsOrEmpty($vl/ВС:ВыработкаВчасах))) then
											if (local:numberNaN($vl/ВС:ВыработкаВчасах/ВС:Часы) != 0 or local:numberNaN($vl/ВС:ВыработкаВчасах/ВС:Минуты) != 0) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												let $value := concat('Не должно быть: Часы = 0, Минуты = 0; у ЗЛ Часы = ',
													local:numberNaN($vl/ВС:ВыработкаВчасах/ВС:Часы), ', Минуты = ', local:numberNaN($vl/ВС:ВыработкаВчасах/ВС:Минуты))
												return local:result(
													local:nodePosition($vl/ВС:ВыработкаВчасах),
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
<Проверка ID="5">
<Описание>В блоке 'ВыработкаВчасах' значение элемента 'Часы' не может превышать 8760</Описание>
<РезультатЗапроса>
{
local:getResult(
					if (count($hours) > 0) then
						for $h in $hours
							return if (local:numberNaN($h/ВС:Часы) <= 8760) then ()
							else
								let $fio := local:dynamic-path($h/ancestor::*[СтажевыйПериод], $pathToFIOContainer)
								let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
								let $restOfSteps := substring-after($pathToSnilsContainer, '/')
								let $snils := for $child in ($h/ancestor::*[СтажевыйПериод]/*[local:name-test(name(), $nextStep)], $h/ancestor::*[СтажевыйПериод]/@*[local:name-test(name(), substring-after($nextStep, '@'))])
												return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
												else $child
								return local:result(
									local:nodePosition($h),
									'',
									'СНИЛС, ФИО',
									concat($snils, ', ', local:getFIO($fio))
								)
					else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>

