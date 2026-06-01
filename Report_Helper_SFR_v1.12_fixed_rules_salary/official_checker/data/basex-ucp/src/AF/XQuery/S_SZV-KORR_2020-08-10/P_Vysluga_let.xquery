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
let $result := if (not(exists($val)) or local:all-whitespace(string($val))) then local:result('0','','','') else number($val)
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
<БлокПроверок ID="ВСЗЛ.ВЛ.1" name="Проверки блока 'Условия досрочного назначения пенсии'">
<Проверка ID="1">
<Описание>Блок 'ЛьготныйСтаж. ВЛ' не может быть пустым: если отсутствуют элементы и блоки  'Основание', 'ВыработкаКалендарная', 'ВыработкаВчасах', 'ДоляСтавки', то  весь блок должен отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ВЛ) > 0) then
									for $vl in $stg/ИС:ЛьготныйСтаж/ИС:ВЛ
										return if (count($vl/child::*) = 0) then
											let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
											let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
											let $restOfSteps := substring-after($pathToSnilsContainer, '/')
											let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
															return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
															else $child
											return local:result(
												local:nodePosition($vl),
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
<Проверка ID="2">
<Описание>Блок 'ЛьготныйСтаж. ВЛ. ВыработкаКалендарная' может присутствовать только для значения 27-15 или ИТС элемента 'ЛьготныйСтаж. ВЛ.Основание'. Одновременно Месяцы и Дни не должны быть равны 0</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ВЛ) > 0) then
									for $vl in $stg/ИС:ЛьготныйСтаж/ИС:ВЛ
										return if (not(local:notExistsOrEmpty($vl/ВС:ВыработкаКалендарная))) then
											if (not(local:notExistsOrEmpty($vl/ИС:Основание)) and $vl/ИС:Основание = ('27-15', 'ИТС') and
												(local:numberNaN($vl/ВС:ВыработкаКалендарная/ВС:ВсеМесяцы) != 0 or local:numberNaN($vl/ВС:ВыработкаКалендарная/ВС:ВсеДни) != 0)) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($vl/ВС:ВыработкаКалендарная),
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
<Проверка ID="3">
<Описание>Блок 'ЛьготныйСтаж. ВЛ. ВыработкаВчасах' может быть заполнен только для оснований 27-ПД (часы), 28-ПД (часы), ЗП80РК(часы), ЗП80ПД(часы), 27-ПДРК (часы), 28-ПДРК (часы), САМОЛЕТ, СПЕЦАВ, ИТСИСП, ЛЕТИСП, ИНСПЕКТ, ОПЫТИСП, ИСПКЛС1, ИТСМАВ, РЕАКТИВН, НОРМСП элемента 'ЛьготныйСтаж. ВЛ. Основание'</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $values := ('27-ПД', '28-ПД', 'ЗП80РК', 'ЗП80ПД', '27-ПДРК', '28-ПДРК', 'САМОЛЕТ', 'СПЕЦАВ', 'ИТСИСП', 'ЛЕТИСП', 'ИНСПЕКТ', 'ОПЫТИСП', 'ИСПКЛС1', 'ИТСМАВ', 'РЕАКТИВН', 'НОРМСП')
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ВЛ) > 0) then
									for $vl in $stg/ИС:ЛьготныйСтаж/ИС:ВЛ
										return if ($vl/ВС:ВыработкаВчасах) then
										if ($vl/ИС:Основание and ($vl/ИС:Основание = $values))
											then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($vl/ВС:ВыработкаВчасах),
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
<Описание>Значение элемента 'ЛьготныйСтаж. ВЛ. ДоляСтавки' для медицинских и педагогических работников (основания ЗП81СМ (с 01.11.1999), ЗП81ГД (с 01.11.1999), ХИРУРСМ (с 01.11.1999), ХИРУРГД (с 01.11.1999), 28-СМ, 27-СМ, 28-ГД, 27-ГД, 28-СМХР, 27-СМХР, 28-ГДХР, 27-ГДХР, ЗП80ПД (с 01.09.2000), 28-ПД, 27-ПД элемента 'ЛьготныйСтаж. ВЛ. Основание') не должно превышать единицы</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $values := ('ЗП81СМ', 'ЗП81ГД', 'ХИРУРСМ', 'ХИРУРГД', '28-СМ', '27-СМ', '28-ГД', '27-ГД', '28-СМХР', '27-СМХР', '28-ГДХР', '27-ГДХР', 'ЗП80ПД', '28-ПД', '27-ПД')
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ВЛ) > 0) then
									for $vl in $stg/ИС:ЛьготныйСтаж/ИС:ВЛ
										return if (not(local:notExistsOrEmpty($vl/ИС:Основание)) and $vl/ИС:Основание = $values and not(local:notExistsOrEmpty($vl/ИС:ДоляСтавки))) then
											if ($vl/ИС:ДоляСтавки <= 1) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($vl/ИС:ДоляСтавки),
													concat('У ЗЛ ДоляСтавки = ', $vl/ИС:ДоляСтавки),
													'СНИЛС, ФИО',
													concat($snils, ', ', local:getFIO($fio))
												)
										else ()
								else ()
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>Значение элемента 'ЛьготныйСтаж. ВЛ. ДоляСтавки' может быть указано только для оснований ЗП81СМ (с 01.11.1999), ЗП81ГД (с 01.11.1999), ХИРУРСМ (с 01.11.1999), ХИРУРГД (с 01.11.1999),  28-СМ, 28-ГД, 28-СМХР, 27-СМ, 27-ГД, 27-СМХР, 27-ГДХР, ЗП80ПД (с 01.09.2000), 28-ПД, 27-ПД, 27-ПДРК элемента 'ЛьготныйСтаж. ВЛ. Основание'</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $values := ('ЗП81СМ', 'ЗП81ГД', 'ХИРУРСМ', 'ХИРУРГД',  '28-СМ', '28-ГД', '28-СМХР', '27-СМ', '27-ГД', '27-СМХР', '27-ГДХР', 'ЗП80ПД', '28-ПД', '27-ПД', '27-ПДРК')
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ВЛ) > 0) then
									for $vl in $stg/ИС:ЛьготныйСтаж/ИС:ВЛ
										return if (not(local:notExistsOrEmpty($vl/ИС:ДоляСтавки))) then
											if (not(local:notExistsOrEmpty($vl/ИС:Основание)) and $vl/ИС:Основание = $values) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($vl/ИС:ДоляСтавки),
													'',
													'СНИЛС, ФИО',
													concat($snils, ', ', local:getFIO($fio))
												)
										else ()
								else ()
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>При указании значений ЗП81СМ, ЗП81ГД, ХИРУРСМ, ХИРУРГД элемента 'ЛьготныйСтаж. ВЛ. Основание' в периоде работы, оканчивающимся до 31.10.1999, блоки и элементы 'ЛьготныйСтаж. ВЛ. ВыработкаКалендарная', 'ЛьготныйСтаж. ВЛ. ВыработкаВчасах', 'ЛьготныйСтаж. ВЛ. ДоляСтавки' должны отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $values := ('ЗП81СМ', 'ЗП81ГД', 'ХИРУРСМ', 'ХИРУРГД')
					for $s in $szv
						return if (count($s/СтажевыйПериод[ИС:Период/УТ:По <= xs:date('1999-10-31')]) > 0) then
							for $stg in $s/СтажевыйПериод[ИС:Период/УТ:По <= xs:date('1999-10-31')]
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ВЛ) > 0) then
									for $vl in $stg/ИС:ЛьготныйСтаж/ИС:ВЛ
										return if (not(local:notExistsOrEmpty($vl/ИС:Основание)) and $vl/ИС:Основание = $values) then
											if (local:notExistsOrEmpty($vl/ВС:ВыработкаВчасах) and local:notExistsOrEmpty($vl/ВС:ВыработкаКалендарная) and local:notExistsOrEmpty($vl/ИС:ДоляСтавки)) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($vl),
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
<Проверка ID="7">
<Описание>Значения ЗП78ГР, ЗП78ВП, ЗП78ФЛ, ЗП78СС, ЗП80ПД, ЗП80РК, ЗП81ГД, ЗП81СМ, ХИРУРГД, ХИРУРСМ, УВД, ИТС элемента 'ЛьготныйСтаж. ВЛ. Основание' могут быть указаны только для периодов работы застрахованного лица с 01.01.1996 по 31.12.2001 включительно</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $values := ('ЗП78ГР', 'ЗП78ВП', 'ЗП78ФЛ', 'ЗП78СС', 'ЗП80ПД', 'ЗП80РК', 'ЗП81ГД', 'ЗП81СМ', 'ХИРУРГД', 'ХИРУРСМ', 'УВД', 'ИТС')
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ВЛ) > 0) then
									for $vl in $stg/ИС:ЛьготныйСтаж/ИС:ВЛ
										return if (not(local:notExistsOrEmpty($vl/ИС:Основание)) and $vl/ИС:Основание = $values) then
											if ($stg/ИС:Период/УТ:С >= xs:date('1996-01-01') and $stg/ИС:Период/УТ:По <= xs:date('2001-12-31')) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($vl),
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
<Проверка ID="8">
<Описание>Значения 27-11ГР, 27-11ВП, 27-12, 27-14, 27-15 элемента 'ЛьготныйСтаж. ВЛ. Основание' могут быть указаны только для периодов работы застрахованного лица начиная с 01.01.2002</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $values := ('27-11ГР', '27-11ВП', '27-12', '27-14', '27-15')
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ВЛ) > 0) then
									for $vl in $stg/ИС:ЛьготныйСтаж/ИС:ВЛ
										return if (not(local:notExistsOrEmpty($vl/ИС:Основание)) and $vl/ИС:Основание = $values) then
											if ($stg/ИС:Период/УТ:С >= xs:date('2002-01-01')) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($vl),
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
<Проверка ID="9">
<Описание>Значения 28-СП, 28-ПД, 28-ПДРК, 28-ГД, 28-СМ, 28-ГДХР, 28-СМХР элемента 'ЛьготныйСтаж. ВЛ. Основание' могут быть указаны только для периодов работы застрахованного лица с 01.01.2002 по 31.12.2008 включительно</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $values := ('28-СП', '28-ПД', '28-ПДРК', '28-ГД', '28-СМ', '28-ГДХР', '28-СМХР')
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ВЛ) > 0) then
									for $vl in $stg/ИС:ЛьготныйСтаж/ИС:ВЛ
										return if (not(local:notExistsOrEmpty($vl/ИС:Основание)) and $vl/ИС:Основание = $values) then
											if ($stg/ИС:Период/УТ:С >= xs:date('2002-01-01') and $stg/ИС:Период/УТ:По <= xs:date('2008-12-31')) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($vl),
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
<Проверка ID="10">
<Описание>Значения ОПЫТИСП, ИСПКЛС1 элемента 'ЛьготныйСтаж. ВЛ. Основание' могут быть указаны только для периодов работы застрахованного лица с 01.01.1996 по 31.12.2009 включительно</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $values := ('ОПЫТИСП', 'ИСПКЛС1')
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ВЛ) > 0) then
									for $vl in $stg/ИС:ЛьготныйСтаж/ИС:ВЛ
										return if (not(local:notExistsOrEmpty($vl/ИС:Основание)) and $vl/ИС:Основание = $values) then
											if ($stg/ИС:Период/УТ:С >= xs:date('1996-01-01') and $stg/ИС:Период/УТ:По <= xs:date('2009-12-31')) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($vl),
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
<Проверка ID="11">
<Описание>При значениях элемента 'ЛьготныйСтаж. ВЛ. Основание' 28-СМ, 27-СМ, 28-ГД, 27-ГД, 28-СМХР, 27-СМХР, 28-ГДХР или 27-ГДХР должен быть указан элемент 'Льготный стаж. ВЛ. ДоляСтавки', а блоки 'ЛьготныйСтаж. ВЛ. ВыработкаВчасах' и 'ЛьготныйСтаж. ВЛ. ВыработкаКалендарная' должны отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $values := ('28-СМ', '27-СМ', '28-ГД', '27-ГД', '28-СМХР', '27-СМХР', '28-ГДХР', '27-ГДХР')
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ВЛ) > 0) then
									for $vl in $stg/ИС:ЛьготныйСтаж/ИС:ВЛ
										let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
										let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
										let $restOfSteps := substring-after($pathToSnilsContainer, '/')
										let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
														return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
														else $child
										return if ($vl[ИС:Основание] and $vl/ИС:Основание = $values) then
											if ($vl[ИС:ДоляСтавки] and not($vl[ВС:ВыработкаВчасах]) and not($vl[ВС:ВыработкаКалендарная])) then ()
											else local:result(
												local:nodePosition($vl),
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
<Проверка ID="12">
<Описание>При значении элемента 'ЛьготныйСтаж. ВЛ. Основание' 28-ПД или 27-ПД должен быть указан элемент 'Льготный стаж. ВЛ. ДоляСтавки', элемент 'ЛьготныйСтаж. ВЛ. ВыработкаВчасах. Минуты' и блок 'ЛьготныйСтаж. ВЛ. ВыработкаКалендарная' должны отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $values := ('28-ПД', '27-ПД')
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ВЛ) > 0) then
									for $vl in $stg/ИС:ЛьготныйСтаж/ИС:ВЛ
										let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
										let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
										let $restOfSteps := substring-after($pathToSnilsContainer, '/')
										let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
														return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
														else $child
										return if ($vl[ИС:Основание] and $vl/ИС:Основание = $values) then
											if ($vl[ИС:ДоляСтавки] and local:numberNaN($vl/ВС:ВыработкаВчасах/ВС:Минуты) = 0 and not($vl[ВС:ВыработкаКалендарная])) then ()
											else local:result(
												local:nodePosition($vl),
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
<Проверка ID="13">
<Описание>При значении элемента 'ЛьготныйСтаж. ВЛ. Основание' ЗП80РК, 28-ПДРК или 27-ПДРК элемент 'Льготный стаж. ВЛ. ДоляСтавки' должен принимать значение 1.00, элемент 'ЛьготныйСтаж. ВЛ. ВыработкаВчасах. Минуты' и блок 'ЛьготныйСтаж. ВЛ. ВыработкаКалендарная' должны отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $values := ('ЗП80РК','28-ПДРК', '27-ПДРК')
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ВЛ) > 0) then
									for $vl in $stg/ИС:ЛьготныйСтаж/ИС:ВЛ
										let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
										let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
										let $restOfSteps := substring-after($pathToSnilsContainer, '/')
										let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
														return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
														else $child
										return if ($vl[ИС:Основание] and $vl/ИС:Основание = $values) then
											if ($vl/ИС:ДоляСтавки = 1.00 and local:numberNaN($vl/ВС:ВыработкаВчасах/ВС:Минуты) = 0 and not($vl[ВС:ВыработкаКалендарная])) then ()
											else local:result(
												local:nodePosition($vl),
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
<Проверка ID="14">
<Описание>При значениях элемента 'ЛьготныйСтаж. ВЛ. Основание' 27-11ГР, 27-11ВП, 27-12, 28-СП, 27-СП, ТВОРЧ15, ТВОРЧ20, ТВОРЧ25, ТВОРЧ30, НОРМАПР, 27-14, СПАСАВ, УЧЛЕТ, ВЫСШПИЛ, ЛЕТРАБ должны отсутствовать блоки 'ЛьготныйСтаж. ВЛ. ВыработкаВчасах', 'ЛьготныйСтаж. ВЛ. ВыработкаКалендарная' и элемент 'ЛьготныйСтаж. ВЛ. Доля ставки'</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $values := ('27-11ГР', '27-11ВП', '27-12', '28-СП', '27-СП', 'ТВОРЧ15', 'ТВОРЧ20', 'ТВОРЧ25', 'ТВОРЧ30', 'НОРМАПР', '27-14', 'СПАСАВ', 'УЧЛЕТ', 'ВЫСШПИЛ', 'ЛЕТРАБ')
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ВЛ) > 0) then
									for $vl in $stg/ИС:ЛьготныйСтаж/ИС:ВЛ
										let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
										let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
										let $restOfSteps := substring-after($pathToSnilsContainer, '/')
										let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
														return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
														else $child
										return if ($vl[ИС:Основание] and $vl/ИС:Основание = $values) then
											if (not($vl[ИС:ДоляСтавки]) and not($vl[ВС:ВыработкаВчасах]) and not($vl[ВС:ВыработкаКалендарная])) then ()
											else local:result(
												local:nodePosition($vl),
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
<Описание>При значениях элемента 'ЛьготныйСтаж. ВЛ. Основание' САМОЛЕТ, СПЕЦАВ, ИТСИСП, ЛЕТИСП, ИНСПЕКТ, ОПЫТИСП, ИСПКЛС1, ИТСМАВ должен присутствовать блок 'ЛьготныйСтаж. ВЛ. ВыработкаВчасах', а блок 'ЛьготныйСтаж. ВЛ. ВыработкаКалендарная' и элемент 'ЛьготныйСтаж. ВЛ. ДоляСтавки' должны отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $values := ('САМОЛЕТ', 'СПЕЦАВ', 'ИТСИСП', 'ЛЕТИСП', 'ИНСПЕКТ', 'ОПЫТИСП', 'ИСПКЛС1', 'ИТСМАВ')
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ВЛ) > 0) then
									for $vl in $stg/ИС:ЛьготныйСтаж/ИС:ВЛ
										let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
										let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
										let $restOfSteps := substring-after($pathToSnilsContainer, '/')
										let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
														return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
														else $child
										return if ($vl[ИС:Основание] and $vl/ИС:Основание = $values) then
											if (not($vl[ИС:ДоляСтавки]) and $vl[ВС:ВыработкаВчасах] and not($vl[ВС:ВыработкаКалендарная])) then ()
											else local:result(
												local:nodePosition($vl),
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
<Проверка ID="16">
<Описание>При значении элемента 'ЛьготныйСтаж. ВЛ. Основание' 27-15 должны отсутствовать блок 'ЛьготныйСтаж. ВЛ. ВыработкаВчасах' и элемент 'ЛьготныйСтаж. ВЛ. ДоляСтавки'</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $values := ('27-15')
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ВЛ) > 0) then
									for $vl in $stg/ИС:ЛьготныйСтаж/ИС:ВЛ
										let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
										let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
										let $restOfSteps := substring-after($pathToSnilsContainer, '/')
										let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
														return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
														else $child
										return if ($vl[ИС:Основание] and $vl/ИС:Основание = $values) then
											if (not($vl[ИС:ДоляСтавки]) and not($vl[ВС:ВыработкаВчасах])) then ()
											else local:result(
												local:nodePosition($vl),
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
<Проверка ID="17">
<Описание>Значения 27-СП, 27-ПД, 27-ПДРК, 27-ГД, 27-СМ, 27-ГДХР, 27-СМХР элемента 'ЛьготныйСтаж. ВЛ. Основание' могут быть указаны только для периодов работы застрахованного лица начиная с 01.01.2009</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $values := ('27-СП', '27-ПД', '27-ПДРК', '27-ГД', '27-СМ', '27-ГДХР', '27-СМХР')
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ВЛ) > 0) then
									for $vl in $stg/ИС:ЛьготныйСтаж/ИС:ВЛ
										return if (not(local:notExistsOrEmpty($vl/ИС:Основание)) and $vl/ИС:Основание = $values) then
											if ($stg/ИС:Период/УТ:С >= xs:date('2009-01-01')) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($vl),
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

