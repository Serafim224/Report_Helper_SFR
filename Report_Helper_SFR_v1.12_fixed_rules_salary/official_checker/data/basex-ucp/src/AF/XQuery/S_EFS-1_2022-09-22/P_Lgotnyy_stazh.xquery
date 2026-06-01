declare default element namespace 'http://пф.рф/ЕФС-1/2022-09-22';
declare namespace УТ = "http://пф.рф/УТ/2017-08-21";
declare namespace ЕФС = "http://пф.рф/ВС/ЕФС/2022-09-22";
declare namespace ВС = "http://пф.рф/ВС/типы/2017-10-23";
declare namespace АФ = "http://пф.рф/АФ/2018-12-07";
declare namespace КВАФ = "http://пф.рф/АФ";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare variable $info:=$root/ЕФС-1;
declare variable $szv:=$info/СЗВ/ЗЛ/СЗВ-СТАЖ;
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
<БлокПроверок ID="ВСЗЛ.ЛСТАЖ.1" name="Блок проверок Льготный стаж">
<Проверка ID="1">
<Описание>Блок 'Льготный стаж' (в случае его наличия) не может быть пустым. Должен быть указан хотя бы один из составляющих блоков (элементов): ТУ, ОУТ, ИС, ДопСведенияИС, ВЛ</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								let $seq := $stg/ЛьготныйСтаж[count(child::*) = 0]
								return if (count($seq) > 0) then
									let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
									let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
									let $restOfSteps := substring-after($pathToSnilsContainer, '/')
									let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
													return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
													else $child
									for $l in $seq
										return local:result(
											local:nodePosition($l),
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
<Проверка ID="3">
<Описание>Если 'ЛьготныйСтаж. ИС. Основание' имеет значение 'ПОЛЕ', то 'ЛьготныйСтаж. ОУТ. Код' должен иметь значение '27-6'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ЛьготныйСтаж) > 0) then
									for $l in $stg/ЛьготныйСтаж
										return if (not(local:notExistsOrEmpty($l/ЕФС:ИС/ЕФС:Основание)) and $l/ЕФС:ИС/ЕФС:Основание = 'ПОЛЕ') then
											if (not(local:notExistsOrEmpty($l/ЕФС:ОУТ)) and $l/ЕФС:ОУТ/ЕФС:Код = '27-6') then ()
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
<Проверка ID="4">
<Описание>Если элемент 'ЛьготныйСтаж. ИС. Основание' имеет значение 'ВОДОЛАЗ' и элемент 'ЛьготныйСтаж. ДопСведенияИС' не равен ДЕКРЕТ, ДОГОВОР, ДЛОТПУСК, ВРНЕТРУД, ВАХТА, МЕСЯЦ, МЕДНЕТРУД, НЕОПЛДОГ или НЕОПЛАВТ, должны быть заполнены блоки 'ЛьготныйСтаж. ОУТ' и 'ЛьготныйСтаж. ИС. ВыработкаВчасах', блок 'ЛьготныйСтаж. ИС. ВыработкаКалендарная' должен отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ЛьготныйСтаж) > 0) then
									for $l in $stg/ЛьготныйСтаж
										return if (not(local:notExistsOrEmpty($l/ЕФС:ИС/ЕФС:Основание)) and $l/ЕФС:ИС/ЕФС:Основание = 'ВОДОЛАЗ' and
											(not($l[ЕФС:ДопСведенияИС]) or ($l[ЕФС:ДопСведенияИС] and not($l/ЕФС:ДопСведенияИС = ('ДЕКРЕТ','ДОГОВОР','ДЛОТПУСК','ВРНЕТРУД','ВАХТА','МЕСЯЦ','МЕДНЕТРУД','НЕОПЛДОГ','НЕОПЛАВТ'))))) then
											if (not(local:notExistsOrEmpty($l/ЕФС:ОУТ)) and not(local:notExistsOrEmpty($l/ЕФС:ИС/ВС:ВыработкаВчасах)) and
												local:notExistsOrEmpty($l/ЕФС:ИС/ВС:ВыработкаКалендарная)) then ()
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
<Проверка ID="9">
<Описание>При указании в элементе 'ЛьготныйСтаж. ДопСведенияИС' значения 'ДЕТИ' отчество застрахованного лица не должно оканчиваться на '-ич'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ЛьготныйСтаж[ЕФС:ДопСведенияИС = 'ДЕТИ']) > 0) then
									let $fio := $s//ФИО
									return if (not(local:notExistsOrEmpty($fio/УТ:Отчество))) then
										if (not(ends-with($fio/УТ:Отчество, 'ич')) and not(ends-with($fio/УТ:Отчество, 'ИЧ'))) then ()
										else
											let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
											let $restOfSteps := substring-after($pathToSnilsContainer, '/')
											let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
															return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
															else $child
											return local:result(
												local:nodePosition($fio/УТ:Отчество),
												'',
												'СНИЛС, ФИО',
												concat($snils, ', ', local:getFIO($fio))
											)
									else ()
								else ()
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>10</КодРезультата>
</Проверка>
<Проверка ID="10">
<Описание>При указании в элементе 'ЛьготныйСтаж. ДопСведенияИС' значения 'ДЕКРЕТ' отчество застрахованного лица не должно оканчиваться на '-ич'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ЛьготныйСтаж[ЕФС:ДопСведенияИС = 'ДЕКРЕТ']) > 0) then
									let $fio := $s//ФИО
									return if (not(local:notExistsOrEmpty($fio/УТ:Отчество))) then
										if (not(ends-with($fio/УТ:Отчество, 'ич')) and not(ends-with($fio/УТ:Отчество, 'ИЧ'))) then ()
										else
											let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
											let $restOfSteps := substring-after($pathToSnilsContainer, '/')
											let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
															return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
															else $child
											return local:result(
												local:nodePosition($fio/УТ:Отчество),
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
<Проверка ID="14">
<Описание>Если указано 'ЛьготныйСтаж. ИС. Основание' - ВОДОЛАЗ, то 'ЛьготныйСтаж. ОУТ. ПозицияСписка' должна иметь значение 12100000-11465</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
					let $zl := $s/parent::*
					return if (count($s/СтажевыйПериод) > 0) then
					for $stg in $s/СтажевыйПериод
					return if (count($stg/ЛьготныйСтаж) > 0) then
					for $l in $stg/ЛьготныйСтаж
					return if (not(local:notExistsOrEmpty($l/ЕФС:ИС/ЕФС:Основание)) and $l/ЕФС:ИС/ЕФС:Основание = 'ВОДОЛАЗ') then
					if (not(local:notExistsOrEmpty($l/ЕФС:ОУТ/ЕФС:ПозицияСписка)) and $l/ЕФС:ОУТ/ЕФС:ПозицияСписка = '12100000-11465') then ()
					else
					let $fio := $zl/УТ:ФИО
					let $snils := $zl/УТ:СНИЛС
					return local:result(
					local:nodePosition($zl),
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
<Описание>Если элемент 'ЛьготныйСтаж. ДопСведенияИС' имеет значение ДЕКРЕТ, ДЛОТПУСК, ВАХТА, МЕСЯЦ, МЕДНЕТРУД или ВРНЕТРУД, блоки 'ЛьготныйСтаж. ИС. ВыработкаВчасах', 'ЛьготныйСтаж. ИС. ВыработкаКалендарная', 'ЛьготныйСтаж. ВЛ. ВыработкаВчасах' и 'ЛьготныйСтаж. ВЛ. ВыработкаКалендарная' должны отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ЛьготныйСтаж) > 0) then
									for $l in $stg/ЛьготныйСтаж
										return if (not(local:notExistsOrEmpty($l/ЕФС:ДопСведенияИС)) and
											$l/ЕФС:ДопСведенияИС = ('ДЕКРЕТ', 'ДЛОТПУСК', 'ВАХТА', 'МЕСЯЦ', 'МЕДНЕТРУД', 'ВРНЕТРУД')) then
											if (local:notExistsOrEmpty($l/ЕФС:ИС/ВС:ВыработкаКалендарная) and local:notExistsOrEmpty($l/ЕФС:ИС/ВС:ВыработкаВчасах) and
												local:notExistsOrEmpty($l/ЕФС:ВЛ/ВС:ВыработкаКалендарная) and local:notExistsOrEmpty($l/ЕФС:ВЛ/ВС:ВыработкаВчасах)) then ()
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
<Описание>При указании значений МЕСЯЦ или МЕДНЕТРУД в элементе 'ЛьготныйСтаж. ДопСведенияИС' требуется обязательное заполнение хотя бы одной из групп реквизитов 'ЛьготныйСтаж. ТУ', 'ЛьготныйСтаж. ОУТ', 'ЛьготныйСтаж. ИС', 'ЛьготныйСтаж. ВЛ'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ЛьготныйСтаж) > 0) then
									for $l in $stg/ЛьготныйСтаж
										return if (not(local:notExistsOrEmpty($l/ЕФС:ДопСведенияИС)) and $l/ЕФС:ДопСведенияИС = ('МЕСЯЦ', 'МЕДНЕТРУД')) then
											if (not(local:notExistsOrEmpty($l/ЕФС:ТУ)) or not(local:notExistsOrEmpty($l/ЕФС:ОУТ)) or not(local:notExistsOrEmpty($l/ЕФС:ИС)) or
												not(local:notExistsOrEmpty($l/ЕФС:ВЛ))) then ()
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
<Описание>Если 'ЛьготныйСтаж. ОУТ. ПозицияСписка' имеет значение 23307000-17541, то 'ЛьготныйСтаж. ТУ. Основание' должно принимать значение Ч31, Ч33, Ч34, Ч35 или Ч36</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ЛьготныйСтаж) > 0) then
									for $l in $stg/ЛьготныйСтаж
										return if (not(local:notExistsOrEmpty($l/ЕФС:ОУТ/ЕФС:ПозицияСписка)) and $l/ЕФС:ОУТ/ЕФС:ПозицияСписка = '23307000-17541') then
											if (not(local:notExistsOrEmpty($l/ЕФС:ТУ))) then
												if ($l/ЕФС:ТУ/ЕФС:Основание = ('Ч31', 'Ч33', 'Ч34', 'Ч35', 'Ч36')) then ()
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
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="33">
<Описание>Если блок 'ЛьготныйСтаж. ИС. ВыработкаКалендарная' указан, а блок 'ЛьготныйСтаж. ИС. ВыработкаВчасах' отсутствует, должно выполняться одно из условий:
- присутствует блок 'ЛьготныйСтаж. ТУ' (при отсутствии элемента 'ЛьготныйСтаж. ТУ. Коэффициент');
- присутствует блок 'ЛьготныйСтаж. ОУТ';
- указано значение УИК104 элемента 'Основание' в текущем блоке 'ЛьготныйСтаж. ИС';
- указано значение РКС, МКС, РКСР, МКСР, МКС-РКСР элемента 'КодТУ' в текущем блоке СтажевыйПериод.ЛьготныйСтаж.ТУ.Основание'.</Описание>
<РезультатЗапроса>
{
local:getResult(
	for $lstg in $szv/СтажевыйПериод/ЛьготныйСтаж
	return
    if (($lstg/ЕФС:ИС/ВС:ВыработкаКалендарная) and not($lstg/ЕФС:ИС/ВС:ВыработкаВчасах)) then
		if ((($lstg/ЕФС:ТУ) and not($lstg/ЕФС:ТУ/ЕФС:Коэффициент)) or ($lstg/ЕФС:ТУ/ЕФС:Основание = ('РКС', 'МКС', 'РКСР', 'МКСР', 'МКС-РКСР'))
			or ($lstg/ЕФС:ОУТ) or
			($lstg/ЕФС:ИС/ЕФС:Основание = 'УИК104')) 
		then ()
        else local:result(local:nodePosition($lstg), '', '', '')
    else()							 
			)
			}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="34">
<Описание>Если в блоке 'ЛьготныйСтаж.ИС' отсутствует элемент 'Основание' или элемент 'ЛьготныйСтаж.ТУ.Основание' и указан один из блоков 'ВыработкаВчасах' или 'ВыработкаКалендарная', то должен быть указан блок ' ЛьготныйСтаж.ОУТ'.</Описание>
<РезультатЗапроса>
{
local:getResult(
	for $lstg in $szv/СтажевыйПериод/ЛьготныйСтаж
	return
    if (not($lstg/ЕФС:ИС/ЕФС:Основание) and not($lstg/ЕФС:ТУ/ЕФС:Основание) and
       (($lstg/ЕФС:ИС/ВС:ВыработкаВчасах) or ($lstg/ЕФС:ИС/ВС:ВыработкаКалендарная)))
    then
      if ($lstg/ЕФС:ОУТ) then()
      else 
        local:result(local:nodePosition($lstg), '', '', '')
    else() 
			)
			}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>

