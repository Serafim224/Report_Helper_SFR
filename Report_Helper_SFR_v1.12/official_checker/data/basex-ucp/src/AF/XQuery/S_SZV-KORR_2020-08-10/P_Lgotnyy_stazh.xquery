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
								let $seq := $stg/ИС:ЛьготныйСтаж[count(child::*) = 0]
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
<Проверка ID="2">
<Описание>Одновременное указание элемента 'Льготный стаж. ТУ. Коэффициент' и блока 'Льготный стаж. ИС. ВыработкаКалендарная' в одном блоке 'СтажевыйПериод. ЛьготныйСтаж' не разрешается</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									for $l in $stg/ИС:ЛьготныйСтаж
										return if (not(local:notExistsOrEmpty($l/ИС:ТУ/ИС:Коэффициент)) and not(local:notExistsOrEmpty($l/ИС:ИС/ВС:ВыработкаКалендарная))) then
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
<Проверка ID="3">
<Описание>Если 'ЛьготныйСтаж. ИС. Основание' имеет значение 'ПОЛЕ', то 'ЛьготныйСтаж. ОУТ. Код' должен иметь значение '27-6'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									for $l in $stg/ИС:ЛьготныйСтаж
										return if (not(local:notExistsOrEmpty($l/ИС:ИС/ИС:Основание)) and $l/ИС:ИС/ИС:Основание = 'ПОЛЕ') then
											if (not(local:notExistsOrEmpty($l/ИС:ОУТ)) and $l/ИС:ОУТ/ИС:Код = '27-6') then ()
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
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									for $l in $stg/ИС:ЛьготныйСтаж
										return if (not(local:notExistsOrEmpty($l/ИС:ИС/ИС:Основание)) and $l/ИС:ИС/ИС:Основание = 'ВОДОЛАЗ' and
											(not($l[ИС:ДопСведенияИС]) or ($l[ИС:ДопСведенияИС] and not($l/ИС:ДопСведенияИС = ('ДЕКРЕТ','ДОГОВОР','ДЛОТПУСК','ВРНЕТРУД','ВАХТА','МЕСЯЦ','МЕДНЕТРУД','НЕОПЛДОГ','НЕОПЛАВТ'))))) then
											if (not(local:notExistsOrEmpty($l/ИС:ОУТ)) and not(local:notExistsOrEmpty($l/ИС:ИС/ВС:ВыработкаВчасах)) and
												local:notExistsOrEmpty($l/ИС:ИС/ВС:ВыработкаКалендарная)) then ()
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
<Проверка ID="6">
<Описание>Если блоков 'СтажевыйПериод. ЛьготныйСтаж' со значением элемента 'ТУ. Основание', отличным от СЕЛО, больше одного, то в каждом из них при указании блока 'ТУ' должно быть указано значение элемента 'ТУ. Коэффициент'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
					where count($s/СтажевыйПериод) > 0						
						for $stg in $s/СтажевыйПериод
						where count($stg/ИС:ЛьготныйСтаж[not(local:notExistsOrEmpty(ИС:ТУ/ИС:Основание)) and ИС:ТУ/ИС:Основание != 'СЕЛО']) >= 2						
							for $l in $stg/ИС:ЛьготныйСтаж[not(local:notExistsOrEmpty(ИС:ТУ/ИС:Основание)) and ИС:ТУ/ИС:Основание != 'СЕЛО']
								return if (not(local:notExistsOrEmpty($l/ИС:ТУ/ИС:Коэффициент))) then ()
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
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="7">
<Описание>Элемент 'ЛьготныйСтаж. ДопСведенияИС' может быть указан только в первом блоке 'ЛьготныйСтаж'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ДопСведенияИС) = 0 or
									(count($stg/ИС:ЛьготныйСтаж/ИС:ДопСведенияИС) = 1 and not(local:notExistsOrEmpty($stg/ИС:ЛьготныйСтаж[1]/ИС:ДопСведенияИС)))) then ()
								else
									let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
									let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
									let $restOfSteps := substring-after($pathToSnilsContainer, '/')
									let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
													return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
													else $child
									for $l in $stg/ИС:ЛьготныйСтаж/ИС:ДопСведенияИС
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
<Проверка ID="8">
<Описание>Если в блоке 'ЛьготныйСтаж. ИС' отсутствует элемент 'Основание' и указан один из блоков 'ВыработкаВчасах' или 'ВыработкаКалендарная (один год)', то должен быть указан блок ' ЛьготныйСтаж. ОУТ'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									for $l in $stg/ИС:ЛьготныйСтаж
										return if (local:notExistsOrEmpty($l/ИС:ИС/ИС:Основание) and
											(not(local:notExistsOrEmpty($l/ИС:ИС/ВС:ВыработкаВчасах)) or not(local:notExistsOrEmpty($l/ИС:ИС/ВС:ВыработкаКалендарная)))) then
											if (not(local:notExistsOrEmpty($l/ИС:ОУТ))) then ()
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
								return if (count($stg/ИС:ЛьготныйСтаж[ИС:ДопСведенияИС = 'ДЕТИ']) > 0) then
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
								return if (count($stg/ИС:ЛьготныйСтаж[ИС:ДопСведенияИС = 'ДЕКРЕТ']) > 0) then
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
<Проверка ID="11">
<Описание>Для периодов работы с 01.01.2002 (включительно) одновременное заполнение блоков 'ЛьготныйСтаж. ОУТ' и 'ЛьготныйСтаж. ВЛ' допускается только в следующих случаях:
		- 'ОУТ. Код' равно 27-1, 'ОУТ. ПозицияСписка' равно 1010100а, 'ВЛ. Основание' равно 27-11ВП или 27-11ГР;
		- 'ОУТ. Код' равно 27-1, 'ОУТ. ПозицияСписка' равно 1010100б или начинается с 1010100г...,1010100д..., 1010300а..., 1010300б..., 10104000..., 1010600а..., 1010600б... и 'ВЛ. Основание' равно 27-11ГР;
		- 'ОУТ. Код' равно 27-2, 'ОУТ. ПозицияСписка' равно 2010100а и 'ВЛ. Основание' равно 27-11ГР;
		- 'ОУТ. Код' равно 27-1, 'ОУТ. ПозицияСписка' равно 1010100е и 'ВЛ. Основание' принимает одно из значений 28-ГД, 28-СМ, 28-СМХР, 28-ГДХР, 27-ГД, 27-СМ, 27-СМХР или 27-ГДХР;
		- 'ОУТ. Код' равно 27-1, 'ОУТ. ПозицияСписка' начинается с 1200200а... и 'ВЛ. Основание' равно 27-12;
		- 'ОУТ. Код' равно 27-2, 'ОУТ. ПозицияСписка' начинается с 22417010..., 22417020... или 23003010... и 'ВЛ. Основание' равно 27-12;
		- 'ОУТ. Код' равно 27-9 и 'ВЛ. Основание' равно 27-12;
		- 'ОУТ. Код' равно 27-2, 'ОУТ. ПозицияСписка' принимает одно из значений: 2260000а, 2260000в, 2260000г, 2260000д, 2260000е, 2260000ж, 22600000-1754б, 22600000-1754в, 22600000-1754г, 22600000-14467,23200000-1754б, 2260000б, 22600000-1754а, 'ВЛ. Основание' принимает одно из значений 28-ГД, 28-СМ, 28-СМХР, 28-ГДХР, 27-ГД, 27-СМ, 27-СМХР или 27-ГДХР;
		- 'ОУТ. Код' равно 28-ОС или 27-ОС и 'ВЛ. Основание' принимает одно из значений 28-ГД, 28-СМ, 28-СМХР, 28-ГДХР, 28-ПД, 28-ПДРК, 27-ГД, 27-СМ, 27-СМХР, 27-ГДХР, 27-ПД или 27-ПДРК;
		- 'ОУТ. Код' равно 27-1, 'ОУТ. ПозицияСписка' начинается с 12300000... и 'ВЛ. Основание' принимает одно из значений 28-ГД, 28-СМ, 28-СМХР, 28-ГДХР, 27-ГД, 27-СМ, 27-СМХР или 27-ГДХР
		- 'ОУТ. Код' равно 27-1, 'ОУТ. ПозицияСписка' равно 12003000-17541 и 'ВЛ. Основание' равно 27-14</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									for $l in $stg/ИС:ЛьготныйСтаж
										let $code := fn:upper-case($l/ИС:ОУТ/ИС:ПозицияСписка)
										return if (count($l/ИС:ОУТ/child::*) > 0 and count($l/ИС:ВЛ/child::*) > 0 and not(local:notExistsOrEmpty($l/ИС:ВЛ/ИС:Основание)) and
											$stg/ИС:Период/УТ:С >= xs:date('2002-01-01')) then
											let $cond1 := if ($l/ИС:ОУТ/ИС:Код = '27-1' and not(local:notExistsOrEmpty($code)) and 
												$code = '1010100А' and $l/ИС:ВЛ/ИС:Основание = ('27-11ВП','27-11ГР')) then true() else false()
											let $cond2 := if ($l/ИС:ОУТ/ИС:Код = '27-1' and not(local:notExistsOrEmpty($code)) and
												(($code = '1010100Б') or starts-with($code,'1010100Г') or
												starts-with($code,'1010100Д') or starts-with($code,'1010300А') or
												starts-with($code,'1010300Б') or starts-with($code,'10104000') or
												starts-with($code,'1010600А') or starts-with($code,'1010600Б')) and
												($l/ИС:ВЛ/ИС:Основание = '27-11ГР')) then true() else false()
											let $cond3 := if (($l/ИС:ОУТ/ИС:Код = '27-2') and not(local:notExistsOrEmpty($code)) and
												($code = '2010100А') and ($l/ИС:ВЛ/ИС:Основание = '27-11ГР')) then true() else false()
											let $cond4 := if (($l/ИС:ОУТ/ИС:Код = '27-1') and not(local:notExistsOrEmpty($code)) and
												($code = '1010100Е') and ($l/ИС:ВЛ/ИС:Основание = ('28-ГД', '28-СМ', '28-СМХР', '28-ГДХР', '27-ГД', '27-СМ', '27-СМХР', '27-ГДХР'))) then true() else false()
											let $cond5 := if (($l/ИС:ОУТ/ИС:Код = '27-1') and not(local:notExistsOrEmpty($code)) and
												starts-with($code,'1200200А') and ($l/ИС:ВЛ/ИС:Основание = '27-12')) then true() else false()
											let $cond6 := if (($l/ИС:ОУТ/ИС:Код = '27-2') and not(local:notExistsOrEmpty($code)) and
												(starts-with($code,'22417010') or starts-with($code,'22417020') or
												starts-with($code,'23003010')) and ($l/ИС:ВЛ/ИС:Основание = '27-12')) then true() else false()
											let $cond7 := if (($l/ИС:ОУТ/ИС:Код = '27-9') and ($l/ИС:ВЛ/ИС:Основание = '27-12')) then true() else false()
											let $cond8 := if (($l/ИС:ОУТ/ИС:Код = '27-2') and not(local:notExistsOrEmpty($code)) and
												(($code = '2260000А') or ($code = '2260000В') or
												($code = '2260000Г') or ($code = '2260000Д') or
												($code = '2260000Е') or ($code = '2260000Ж') or
												($code = '22600000-1754Б') or ($code = '22600000-1754В') or
												($code = '22600000-1754Г') or ($code = '22600000-14467') or
												($code = '23200000-1754Б') or ($code = '2260000Б') or
												($code = '22600000-1754А')) and ($l/ИС:ВЛ/ИС:Основание = ('28-ГД', '28-СМ', '28-СМХР', '28-ГДХР', '27-ГД', '27-СМ', '27-СМХР', '27-ГДХР'))) then true() else false()
											let $cond9 := if (($l/ИС:ОУТ/ИС:Код = ('27-ОС', '28-ОС')) and ($l/ИС:ВЛ/ИС:Основание = ('28-ГД', '28-СМ', '28-СМХР', '28-ГДХР', '28-ПД', '28-ПДРК', '27-ГД', '27-СМ', '27-СМХР', '27-ГДХР', '27-ПД', '27-ПДРК'))) then true() else false()
											let $cond10 := if (($l/ИС:ОУТ/ИС:Код = '27-1') and not(local:notExistsOrEmpty($code)) and
												starts-with($code,'12300000') and ($l/ИС:ВЛ/ИС:Основание = ('28-ГД', '28-СМ', '28-СМХР', '28-ГДХР', '27-ГД', '27-СМ', '27-СМХР', '27-ГДХР'))) then true() else false()
											let $cond11 := if ($l/ИС:ОУТ/ИС:Код = '27-1' and not(local:notExistsOrEmpty($code)) and
												$code = '12003000-17541' and $l/ИС:ВЛ/ИС:Основание = '27-14') then true() else false()
											return if ($cond1 or $cond2 or $cond3 or $cond4 or $cond5 or $cond6 or $cond7 or $cond8 or $cond9 or $cond10 or $cond11) then ()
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
<Проверка ID="12">
<Описание>'ЛьготныйСтаж. ИС. Основание' может принимать значение СЕЗОН только одном из следующих случаев:
		- блок 'ЛьготныйСтаж. ОУТ' и 'ЛьготныйСтаж. ВЛ' отсутствуют;
		- 'ЛьготныйСтаж. ОУТ. Код' равен 27-1 или ЗП12А и 'ЛьготныйСтаж. ОУТ. ПозицияСписка' начинается с 1200200а, 12100000 (кроме 12100000-11465);
		- 'ЛьготныйСтаж. ОУТ. Код' равен 27-2 или ЗП12Б и 'ЛьготныйСтаж. ОУТ. ПозицияСписка' начинается с 230, 2200, 224, 232;
		- 'ЛьготныйСтаж. ОУТ. Код' принимает одно из значений ЗП12И, 27-9, ЗП12Е, 27-6, ЗП12Ж, 27-7, ЗП12И, 27-9, ЗП12М, 28-ОС, 27-ОС, ЗП12З или 27-8</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									for $l in $stg/ИС:ЛьготныйСтаж
										let $code := fn:upper-case($l/ИС:ОУТ/ИС:ПозицияСписка)
										return if (not(local:notExistsOrEmpty($l/ИС:ИС/ИС:Основание)) and $l/ИС:ИС/ИС:Основание = 'СЕЗОН') then
											let $cond1 := if (local:notExistsOrEmpty($l/ИС:ОУТ) and local:notExistsOrEmpty($l/ИС:ВЛ)) then true() else false()
											let $cond2 := if (not(local:notExistsOrEmpty($l/ИС:ОУТ)) and $l/ИС:ОУТ/ИС:Код = ('27-1', 'ЗП12А') and not(local:notExistsOrEmpty($code))
												and (starts-with($code,'1200200А') or (starts-with($code,'12100000') and $code != '12100000-11465'))) then true() else false()
											let $cond3 := if (not(local:notExistsOrEmpty($l/ИС:ОУТ)) and $l/ИС:ОУТ/ИС:Код = ('27-2', 'ЗП12Б') and not(local:notExistsOrEmpty($code))
												and (starts-with($code,'230') or starts-with($code,'2200') or
												starts-with($code,'224') or starts-with($code,'232'))) then true() else false()
											let $cond4 := if (not(local:notExistsOrEmpty($l/ИС:ОУТ)) and
												$l/ИС:ОУТ/ИС:Код = ('ЗП12И', '27-9', 'ЗП12Е', '27-6', 'ЗП12Ж', '27-7', 'ЗП12И', '27-9', 'ЗП12М', '28-ОС', '27-ОС', 'ЗП12З', '27-8')) then true() else false()
											return if ($cond1 or $cond2 or $cond3 or $cond4) then ()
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
<Проверка ID="13">
<Описание>Если 'ЛьготныйСтаж. ОУТ. Код' равен 27-1 или ЗП12А, 'ЛьготныйСтаж. ОУТ. ПозицияСписка' имеет значение 12100000-11465, то должно быть указано 'ЛьготныйСтаж. ИС. Основание' равное ВОДОЛАЗ</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									for $l in $stg/ИС:ЛьготныйСтаж
										return if (not(local:notExistsOrEmpty($l/ИС:ОУТ)) and $l/ИС:ОУТ/ИС:Код = ('27-1', 'ЗП12А') and not(local:notExistsOrEmpty($l/ИС:ОУТ/ИС:ПозицияСписка)) and
											$l/ИС:ОУТ/ИС:ПозицияСписка = '12100000-11465') then
											if (not(local:notExistsOrEmpty($l/ИС:ИС/ИС:Основание)) and $l/ИС:ИС/ИС:Основание = 'ВОДОЛАЗ') then ()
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
<Проверка ID="14">
<Описание>Если указано 'ЛьготныйСтаж. ИС. Основание' - ВОДОЛАЗ, то 'ЛьготныйСтаж. ОУТ. ПозицияСписка' должна иметь значение 12100000-11465</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									for $l in $stg/ИС:ЛьготныйСтаж
										return if (not(local:notExistsOrEmpty($l/ИС:ИС/ИС:Основание)) and $l/ИС:ИС/ИС:Основание = 'ВОДОЛАЗ') then
											if (not(local:notExistsOrEmpty($l/ИС:ОУТ/ИС:ПозицияСписка)) and $l/ИС:ОУТ/ИС:ПозицияСписка = '12100000-11465') then ()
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
<Описание>Если 'ЛьготныйСтаж. ОУТ. ПозицияСписка' имеет значение 12003000-17541, то 'ЛьготныйСтаж. ОУТ. Код' должен быть равен 27-1 и 'ЛьготныйСтаж. ВЛ. Основание' должно быть равно 27-14, либо 'ЛьготныйСтаж. ОУТ. Код' должен быть равен ЗП12А и 'ЛьготныйСтаж. ВЛ. Основание' должно быть равно УВД</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									for $l in $stg/ИС:ЛьготныйСтаж
										return if (not(local:notExistsOrEmpty($l/ИС:ОУТ/ИС:ПозицияСписка)) and $l/ИС:ОУТ/ИС:ПозицияСписка = '12003000-17541') then
											if (
												not(local:notExistsOrEmpty($l/ИС:ОУТ)) and not(local:notExistsOrEmpty($l/ИС:ВЛ/ИС:Основание)) and
												($l/ИС:ОУТ/ИС:Код = '27-1' and $l/ИС:ВЛ/ИС:Основание = '27-14') or
												($l/ИС:ОУТ/ИС:Код = 'ЗП12А' and $l/ИС:ВЛ/ИС:Основание = 'УВД')
											)
											then ()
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
<Проверка ID="17">
<Описание>Если элемент 'ЛьготныйСтаж. ДопСведенияИС' имеет значение АДМИНИСТР, НЕОПЛ, ОБЩЕСТ, СДКРОВ, ОТСТРАН, ПРОСТОЙ, УЧОТПУСК, ДЛДЕТИ, ЧАЭС, ДОПВЫХ, ДЕТИПРЛ блок 'ЛьготныйСтаж. ТУ' должен отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									for $l in $stg/ИС:ЛьготныйСтаж
										return if (not(local:notExistsOrEmpty($l/ИС:ДопСведенияИС)) and
											$l/ИС:ДопСведенияИС = ('АДМИНИСТР', 'НЕОПЛ', 'ОБЩЕСТ', 'СДКРОВ', 'ОТСТРАН', 'ПРОСТОЙ', 'УЧОТПУСК', 'ДЛДЕТИ', 'ЧАЭС', 'ДОПВЫХ', 'ДЕТИПРЛ')) then
											if (local:notExistsOrEmpty($l/ИС:ТУ)) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($l/ИС:ТУ),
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
<Проверка ID="18">
<Описание>Если элемент 'ЛьготныйСтаж. ДопСведенияИС' имеет значение АДМИНИСТР, ДЕТИ, НЕОПЛ, ОБЩЕСТ, СДКРОВ, ОТСТРАН, ПРОСТОЙ, УЧОТПУСК, ДЛДЕТИ, ЧАЭС, ДОПВЫХ или ДЕТИПРЛ, блоки 'ЛьготныйСтаж. ОУТ', 'ЛьготныйСтаж. ИС' и 'ЛьготныйСтаж. ВЛ' должны отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									for $l in $stg/ИС:ЛьготныйСтаж
										return if (not(local:notExistsOrEmpty($l/ИС:ДопСведенияИС)) and
											$l/ИС:ДопСведенияИС = ('ДЕТИ', 'АДМИНИСТР', 'НЕОПЛ', 'ОБЩЕСТ', 'СДКРОВ', 'ОТСТРАН', 'ПРОСТОЙ', 'УЧОТПУСК', 'ДЛДЕТИ', 'ЧАЭС', 'ДОПВЫХ', 'ДЕТИПРЛ')) then
											if (local:notExistsOrEmpty($l/ИС:ОУТ) and local:notExistsOrEmpty($l/ИС:ИС) and local:notExistsOrEmpty($l/ИС:ВЛ)) then ()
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
<Описание>Если элемент 'ЛьготныйСтаж. ДопСведенияИС' имеет значение ДЕКРЕТ, ДЛОТПУСК, ВАХТА, МЕСЯЦ, МЕДНЕТРУД или ВРНЕТРУД, блоки 'ЛьготныйСтаж. ИС. ВыработкаВчасах', 'ЛьготныйСтаж. ИС. ВыработкаКалендарная', 'ЛьготныйСтаж. ВЛ. ВыработкаВчасах' и 'ЛьготныйСтаж. ВЛ. ВыработкаКалендарная' должны отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									for $l in $stg/ИС:ЛьготныйСтаж
										return if (not(local:notExistsOrEmpty($l/ИС:ДопСведенияИС)) and
											$l/ИС:ДопСведенияИС = ('ДЕКРЕТ', 'ДЛОТПУСК', 'ВАХТА', 'МЕСЯЦ', 'МЕДНЕТРУД', 'ВРНЕТРУД')) then
											if (local:notExistsOrEmpty($l/ИС:ИС/ВС:ВыработкаКалендарная) and local:notExistsOrEmpty($l/ИС:ИС/ВС:ВыработкаВчасах) and
												local:notExistsOrEmpty($l/ИС:ВЛ/ВС:ВыработкаКалендарная) and local:notExistsOrEmpty($l/ИС:ВЛ/ВС:ВыработкаВчасах)) then ()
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
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									for $l in $stg/ИС:ЛьготныйСтаж
										return if (not(local:notExistsOrEmpty($l/ИС:ДопСведенияИС)) and $l/ИС:ДопСведенияИС = ('МЕСЯЦ', 'МЕДНЕТРУД')) then
											if (not(local:notExistsOrEmpty($l/ИС:ТУ)) or not(local:notExistsOrEmpty($l/ИС:ОУТ)) or not(local:notExistsOrEmpty($l/ИС:ИС)) or
												not(local:notExistsOrEmpty($l/ИС:ВЛ))) then ()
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
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									for $l in $stg/ИС:ЛьготныйСтаж
										return if (not(local:notExistsOrEmpty($l/ИС:ОУТ/ИС:ПозицияСписка)) and $l/ИС:ОУТ/ИС:ПозицияСписка = '23307000-17541') then
											if (not(local:notExistsOrEmpty($l/ИС:ТУ))) then
												if ($l/ИС:ТУ/ИС:Основание = ('Ч31', 'Ч33', 'Ч34', 'Ч35', 'Ч36')) then ()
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
<Проверка ID="22">
<Описание>Для периодов работы до 31.12.2001 (включительно) одновременное заполнение блоков 'ЛьготныйСтаж. ОУТ' и 'ЛьготныйСтаж. ВЛ' допускается только в следующих случаях:
			- 'ОУТ. Код' равно ЗП12А, 'ОУТ. ПозицияСписка' равно 1010100а, 'ВЛ. Основание' равно ЗП78ВП или ЗП78ГР;
			- 'ОУТ. Код' равно ЗП12А, 'ОУТ. ПозицияСписка' равно 1010100б или начинается с 1010100г...,1010100д..., 1010300а..., 1010300б..., 10104000..., 1010600а..., 1010600б... и 'ВЛ. Основание' равно ЗП78ГР;
			- 'ОУТ. Код' равно ЗП12Б, 'ОУТ. ПозицияСписка' равно 2010100а и 'ВЛ. Основание' равно ЗП78ГР;
			- 'ОУТ. Код' равно ЗП12А, 'ОУТ. ПозицияСписка' равно 1010100е и 'ВЛ. Основание' принимает одно из значений ЗП81ГД, ЗП81СМ, ХИРУРСМ или ХИРУРГД;
			- 'ОУТ. Код' равно ЗП12А, 'ОУТ. ПозицияСписка' начинается с 1200200а... и 'ВЛ. Основание' равно ЗП78ФЛ;
			- 'ОУТ. Код' равно ЗП12Б, 'ОУТ. ПозицияСписка' начинается с 22417010..., 22417020... или 23003010... и 'ВЛ. Основание' равно ЗП78ФЛ;
			- 'ОУТ. Код' равно ЗП12И и 'ВЛ. Основание' равно ЗП78ФЛ;
			- 'ОУТ. Код' равно ЗП12Б, 'ОУТ. ПозицияСписка' принимает одно из значений: 2260000а, 2260000в, 2260000г, 2260000д, 2260000е, 2260000ж, 22600000-1754б, 22600000-1754в, 22600000-1754г, 22600000-14467, 22600000-1754а, 2260000б, 23200000-1754б, 'ВЛ. Основание' принимает одно из значений ЗП81ГД, ЗП81СМ, ХИРУРСМ или ХИРУРГД;
			- 'ОУТ. Код' равно ЗП12А, 'ОУТ. ПозицияСписка' начинается с 12300000... и 'ВЛ. Основание' равно ЗП81ГД, ЗП81СМ, ХИРУРСМ или ХИРУРГД;
			- 'ОУТ. Код' равно ЗП12Б, 'ОУТ. ПозицияСписка' равна 2260000б или 22600000-1754а и 'ВЛ. Основание' равно ЗП81ГД, ЗП81СМ, ХИРУРСМ, ХИРУРГД;
			- 'ОУТ. Код' равно ЗП12Л и 'ВЛ. Основание' равно ЗП78СС;
			- 'ОУТ. Код' равно ЗП12М и 'ВЛ. Основание' принимает одно из значений ЗП81ГД, ЗП81СМ, ХИРУРСМ, ХИРУРГД, ЗП80ПД или ЗП80РК;
			- 'ОУТ. Код' равно ЗП12А, 'ОУТ. ПозицияСписка' равно 12003000-17541 и 'ВЛ. Основание' равно УВД</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									for $l in $stg/ИС:ЛьготныйСтаж
										let $code := fn:upper-case($l/ИС:ОУТ/ИС:ПозицияСписка)
										return if (count($l/ИС:ОУТ/child::*) > 0 and count($l/ИС:ВЛ/child::*) > 0 and not(local:notExistsOrEmpty($l/ИС:ВЛ/ИС:Основание)) and
											$stg/ИС:Период/УТ:По <= xs:date('2001-12-31')) then
											let $cond1 := if ($l/ИС:ОУТ/ИС:Код = 'ЗП12А' and not(local:notExistsOrEmpty($code)) and 
												$code = '1010100А' and $l/ИС:ВЛ/ИС:Основание = ('ЗП78ВП','ЗП78ГР')) then true() else false()
											let $cond2 := if ($l/ИС:ОУТ/ИС:Код = 'ЗП12А' and not(local:notExistsOrEmpty($code)) and
												(($code = '1010100Б') or starts-with($code,'1010100Г') or
												starts-with($code,'1010100Д') or starts-with($code,'1010300А') or
												starts-with($code,'1010300Б') or starts-with($code,'10104000') or
												starts-with($code,'1010600А') or starts-with($code,'1010600Б')) and
												($l/ИС:ВЛ/ИС:Основание = 'ЗП78ГР')) then true() else false()
											let $cond3 := if (($l/ИС:ОУТ/ИС:Код = 'ЗП12Б') and not(local:notExistsOrEmpty($code)) and
												($code = '2010100А') and ($l/ИС:ВЛ/ИС:Основание = 'ЗП78ГР')) then true() else false()
											let $cond4 := if (($l/ИС:ОУТ/ИС:Код = 'ЗП12А') and not(local:notExistsOrEmpty($code)) and
												($code = '1010100Е') and ($l/ИС:ВЛ/ИС:Основание = ('ЗП81ГД', 'ЗП81СМ', 'ХИРУРСМ', 'ХИРУРГД'))) then true() else false()
											let $cond5 := if (($l/ИС:ОУТ/ИС:Код = 'ЗП12А') and not(local:notExistsOrEmpty($code)) and
												starts-with($code,'1200200А') and ($l/ИС:ВЛ/ИС:Основание = 'ЗП78ФЛ')) then true() else false()
											let $cond6 := if (($l/ИС:ОУТ/ИС:Код = 'ЗП12Б') and not(local:notExistsOrEmpty($code)) and
												(starts-with($code,'22417010') or starts-with($code,'22417020') or
												starts-with($code,'23003010')) and ($l/ИС:ВЛ/ИС:Основание = 'ЗП78ФЛ')) then true() else false()
											let $cond7 := if (($l/ИС:ОУТ/ИС:Код = 'ЗП12И') and ($l/ИС:ВЛ/ИС:Основание = 'ЗП78ФЛ')) then true() else false()
											let $cond8 := if (($l/ИС:ОУТ/ИС:Код = 'ЗП12Б') and not(local:notExistsOrEmpty($code)) and
												(($code = '2260000А') or ($code = '2260000В') or
												($code = '2260000Г') or ($code = '2260000Д') or
												($code = '2260000Е') or ($code = '2260000Ж') or
												($code = '22600000-1754Б') or ($code = '22600000-1754В') or
												($code = '22600000-1754Г') or ($code = '22600000-14467') or
												($code = '22600000-1754А') or ($code = '2260000Б') or
												($code = '23200000-1754Б')) and ($l/ИС:ВЛ/ИС:Основание = ('ЗП81ГД', 'ЗП81СМ', 'ХИРУРСМ', 'ХИРУРГД'))) then true() else false()
											let $cond9 := if (($l/ИС:ОУТ/ИС:Код = 'ЗП12А') and not(local:notExistsOrEmpty($code)) and
												starts-with($code,'12300000') and ($l/ИС:ВЛ/ИС:Основание = ('ЗП81ГД', 'ЗП81СМ', 'ХИРУРСМ', 'ХИРУРГД'))) then true() else false()
											let $cond10 := if (($l/ИС:ОУТ/ИС:Код = 'ЗП12Б') and not(local:notExistsOrEmpty($code)) and
												($code = '2260000Б' or $code = '22600000-1754А') and
												$l/ИС:ВЛ/ИС:Основание = ('ЗП81ГД', 'ЗП81СМ', 'ХИРУРСМ', 'ХИРУРГД')) then true() else false()
											let $cond11 := if ($l/ИС:ОУТ/ИС:Код = 'ЗП12Л' and $l/ИС:ВЛ/ИС:Основание = 'ЗП78СС') then true() else false()
											let $cond12 := if ($l/ИС:ОУТ/ИС:Код = 'ЗП12М' and $l/ИС:ВЛ/ИС:Основание = ('ЗП81ГД', 'ЗП81СМ', 'ХИРУРСМ', 'ХИРУРГД', 'ЗП80ПД', 'ЗП80РК')) then true() else false()
											let $cond13 := if ($l/ИС:ОУТ/ИС:Код = 'ЗП12А' and $l/ИС:ВЛ/ИС:Основание = 'УВД' and $code = '12003000-17541') then true() else false()
											return if ($cond1 or $cond2 or $cond3 or $cond4 or $cond5 or $cond6 or $cond7 or $cond8 or $cond9 or $cond10 or $cond11 or $cond12 or $cond13) then ()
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
<Проверка ID="23">
<Описание>Если 'ЛьготныйСтаж. ОУТ. Код' равен 27-1 или ЗП12А, 'ЛьготныйСтаж. ОУТ. ПозицияСписка' имеет значение 12100000-11465, 'ЛьготныйСтаж. ИС. Основание' равно ВОДОЛАЗ, то блок 'ЛьготныйСтаж. ИС. ВыработкаВчасах' может отсутствовать, только если элемент 'ЛьготныйСтаж. ДопСведенияИС' равен ДЕКРЕТ, ДЛОТПУСК, ВРНЕТРУД, ВАХТА, МЕСЯЦ или МЕДНЕТРУД</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									for $l in $stg/ИС:ЛьготныйСтаж
										return if (not(local:notExistsOrEmpty($l/ИС:ОУТ)) and $l/ИС:ОУТ/ИС:Код = ('27-1', 'ЗП12А') and not(local:notExistsOrEmpty($l/ИС:ОУТ/ИС:ПозицияСписка)) and
											$l/ИС:ОУТ/ИС:ПозицияСписка = '12100000-11465' and not(local:notExistsOrEmpty($l/ИС:ИС/ИС:Основание)) and $l/ИС:ИС/ИС:Основание = 'ВОДОЛАЗ') then
											if (not(local:notExistsOrEmpty($l/ИС:ИС/ВС:ВыработкаВчасах))) then ()
											else
												if ($l[ИС:ДопСведенияИС] and $l/ИС:ДопСведенияИС = ('ДЕКРЕТ', 'ДЛОТПУСК', 'ВРНЕТРУД', 'ВАХТА', 'МЕСЯЦ', 'МЕДНЕТРУД')) then ()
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
<Проверка ID="25">
<Описание>Если  элемент 'ЛьготныйСтаж.ИС.Основание' имеет значение ВИРУС, то в элементе 'ЛьготныйСтаж.ОУТ.Код' должен быть указан код 27-1 в сочетании с кодами позиции Списка № 1 – 12300000-17541, 12300000-20426, 12300000-24577, 12300000-24713 ИЛИ  код 27-2 в сочетании с кодами позиции Списка № 2 – 2260000а, 2260000в, 2260000е, 2260000ж, 22600000-1754в, 22600000-14467    И (ИЛИ) в элементе 'ЛьготныйСтаж.ВЛ.Основание' должен быть указан один из кодов 27-ГД, 27-СМ, 27-ГДХР, 27-СМХР</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж[ИС:ИС/ИС:Основание = 'ВИРУС']) > 0) then
									for $l in $stg/ИС:ЛьготныйСтаж[ИС:ИС/ИС:Основание = 'ВИРУС']
									let $code := fn:upper-case($l/ИС:ОУТ/ИС:ПозицияСписка)
										let $cond1 := if (not(local:notExistsOrEmpty($l/ИС:ОУТ)) and $l/ИС:ОУТ/ИС:Код = '27-1' and not(local:notExistsOrEmpty($l/ИС:ОУТ/ИС:ПозицияСписка)) and
											$l/ИС:ОУТ/ИС:ПозицияСписка = ('12300000-17541', '12300000-20426', '12300000-24577', '12300000-24713')) then true() else false()
										let $cond2 := if (not(local:notExistsOrEmpty($l/ИС:ОУТ)) and $l/ИС:ОУТ/ИС:Код = '27-2' and not(local:notExistsOrEmpty($code)) and
											(($code = '2260000А') or ($code = '2260000В') or
											($code = '2260000Е') or ($code = '2260000Ж') or
											($code = '22600000-1754В') or ($code = '22600000-14467'))) then true() else false()
										let $cond3 := if ($l/ИС:ВЛ/ИС:Основание = ('27-ГД', '27-СМ', '27-ГДХР', '27-СМХР')) then true() else false()
										return if ($cond1 or $cond2 or $cond3 or ($cond1 and $cond3) or ($cond2 and $cond3)) then ()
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
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="26">
<Описание>Если элемент «ЛьготныйСтаж. ДопСведенияИС» принимает значение «КВАЛИФ», то блок «ЛьготныйСтаж. ИС. Основание» не может принимать значение «СЕЗОН»</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									for $l in $stg/ИС:ЛьготныйСтаж
										return if (not(local:notExistsOrEmpty($l/ИС:ДопСведенияИС)) and
											$l/ИС:ДопСведенияИС = 'КВАЛИФ') then
											if (local:notExistsOrEmpty($l/ИС:ИС/ИС:Основание) or not($l/ИС:ИС/ИС:Основание = 'СЕЗОН')) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($l/ИС:ИС/ИС:Основание),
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
<Проверка ID="27">
<Описание>Если элемент «ЛьготныйСтаж. ДопСведенияИС» принимает значение «ДЕТИ» то элемент «ЛьготныйСтаж. ТУ. Основание» не может принимать значения «РКС», «МКС», «РКСМ», «МКСР», «Ч31», «Ч33», «Ч34», «Ч35», «Ч36»</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									for $l in $stg/ИС:ЛьготныйСтаж
										return if (not(local:notExistsOrEmpty($l/ИС:ДопСведенияИС)) and
											$l/ИС:ДопСведенияИС = 'ДЕТИ') then
											if (local:notExistsOrEmpty($l/ИС:ТУ/ИС:Основание) or
											not($l/ИС:ТУ/ИС:Основание = ('РКС', 'МКС', 'РКСМ', 'МКСР', 'Ч31', 'Ч33', 'Ч34', 'Ч35', 'Ч36'))) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($l/ИС:ТУ/ИС:Основание),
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
<Проверка ID="28">
<Описание>Если элемент «ЛьготныйСтаж.ИС.Основание» имеет значение «ВИРУС», то дата окончания стажевого периода должна быть указана в промежутке с 01.01.2020 по 30.09.2020 включительно</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									for $l in $stg/ИС:ЛьготныйСтаж
										return if (not(local:notExistsOrEmpty($l/ИС:ИС/ИС:Основание)) and
											$l/ИС:ИС/ИС:Основание = 'ВИРУС') then
											if (($stg/ИС:Период/УТ:По >= xs:date('2020-01-01')) and ($stg/ИС:Период/УТ:По <= xs:date('2020-09-30'))) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($l/ИС:ИС/ИС:Основание),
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
<Проверка ID="29">
<Описание>Если элемент «ЛьготныйСтаж.ИС.Основание» имеет значение «ВИРУС», то дата начала стажевого периода должна быть указана в промежутке с 01.01.2020 по 30.09.2020 включительно</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									for $l in $stg/ИС:ЛьготныйСтаж
										return if (not(local:notExistsOrEmpty($l/ИС:ИС/ИС:Основание)) and
											$l/ИС:ИС/ИС:Основание = 'ВИРУС') then
											if (($stg/ИС:Период/УТ:С >= xs:date('2020-01-01')) and ($stg/ИС:Период/УТ:С <= xs:date('2020-09-30'))) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($l/ИС:ИС/ИС:Основание),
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
<Проверка ID="30">
<Описание>Если элемент 'ЛьготныйСтаж. ДопСведенияИС' имеет значение КВАЛИФ 'ЛьготныйСтаж. ТУ' не может принимать значение СЕЛО, Ч33, Ч34, Ч35, Ч36</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									for $l in $stg/ИС:ЛьготныйСтаж
										return if (not(local:notExistsOrEmpty($l/ИС:ДопСведенияИС)) and
											$l/ИС:ДопСведенияИС = 'КВАЛИФ') then
											if (local:notExistsOrEmpty($l/ИС:ТУ/ИС:Основание) or
											not($l/ИС:ТУ/ИС:Основание = ('СЕЛО', 'Ч33', 'Ч34', 'Ч35', 'Ч36'))) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($l/ИС:ТУ/ИС:Основание),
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
<Проверка ID="32">
<Описание>Если элемент 'ЛьготныйСтаж. ДопСведенияИС' имеет значение ВОЕНСЛ, - блоки 'ЛьготныйСтаж. ТУ', 'ЛьготныйСтаж. ОУТ', 'ЛьготныйСтаж. ИС' и 'ЛьготныйСтаж. ВЛ' должны отсутствовать, и графа 14 'Сведения о периодах, засчитываемых в страховой стаж безработным' не может принимать значение БЕЗР</Описание>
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
											if (local:notExistsOrEmpty($l/ИС:ТУ)
											  and local:notExistsOrEmpty($l/ИС:ВЛ)
											  and local:notExistsOrEmpty($l/ИС:ОУТ)
											  and local:notExistsOrEmpty($l/ИС:ИС)
											  and local:notExistsOrEmpty($stg/КатегорияЗЛ)) then ()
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

