declare default element namespace 'http://пф.рф/ВС/СЗВ-ИСХ/2018-11-20';
declare namespace УТ = "http://пф.рф/УТ/2017-08-21";
declare namespace АФ = "http://пф.рф/АФ/2017-08-21";
declare namespace ВС = "http://пф.рф/ВС/типы/2017-10-23";
declare namespace ИС = "http://пф.рф/ВС/ИС/типы/2018-11-20";
declare namespace РВ = "http://пф.рф/ВС/РВ/типы/2017-12-27";
declare namespace КВАФ = "http://пф.рф/АФ";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare variable $dictFile as xs:string external;
declare variable $szv:=$root/СЗВ-ИСХ;
declare variable $stg:=$szv/СтажевыйПериод;
declare variable $codePosition:=$stg//child::*[local-name(.) = 'ПозицияСписка'];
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
<БлокПроверок ID="ВСЗЛ.ОУТ.1" name="Блок проверок Особые условия труда">
<Проверка ID="1">
<Описание>Блок 'ЛьготныйСтаж. ОУТ' не может быть пустым: если отсутствуют элементы 'Код' и 'ПозицияСписка', весь блок должен отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ОУТ) > 0) then
									for $out in $stg/ИС:ЛьготныйСтаж/ИС:ОУТ
										return if (count($out/child::*) = 0) then
											let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
											let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
											let $restOfSteps := substring-after($pathToSnilsContainer, '/')
											let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
															return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
															else $child
											return local:result(
												local:nodePosition($out),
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
<Описание>Если элемент 'ЛьготныйСтаж. ОУТ. Код' имеет значение '27-1' или ЗП12А, элемент 'ЛьготныйСтаж. ОУТ. ПозицияСписка' должен быть указан и начинаться с '1'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ОУТ) > 0) then
									for $out in $stg/ИС:ЛьготныйСтаж/ИС:ОУТ
										return if ($out/ИС:Код = ('27-1', 'ЗП12А')) then
											if (not(local:notExistsOrEmpty($out/ИС:ПозицияСписка)) and starts-with($out/ИС:ПозицияСписка, '1')) then ()
											else 
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($out),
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
<Описание>Если элемент 'ЛьготныйСтаж. ОУТ. Код' имеет значение '27-2' или ЗП12Б, элемент 'ЛьготныйСтаж. ОУТ. ПозицияСписка' должен быть указан и начинаться с '2', '1010300Б', '1010100Г' или с '1010100Д'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ОУТ) > 0) then
									for $out in $stg/ИС:ЛьготныйСтаж/ИС:ОУТ
										let $code := if (not(local:notExistsOrEmpty($out/ИС:ПозицияСписка))) then fn:upper-case($out/ИС:ПозицияСписка) else ''
										return if ($out/ИС:Код = ('27-2', 'ЗП12Б')) then										
											if (not(local:notExistsOrEmpty($out/ИС:ПозицияСписка)) and (starts-with($code, '2') or
												starts-with($code, '1010300Б') or starts-with($code, '1010100Г') or starts-with($code, '1010100Д'))) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($out),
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
<Проверка ID="5">
<Описание>Значения ЗП12А, ЗП12Б, ЗП12В, ЗП12Г, ЗП12Д, ЗП12Е, ЗП12Ж, ЗП12З, ЗП12И, ЗП12К, ЗП12Л, ЗП12М, ЗП12О, СЕВ26 элемента 'ЛьготныйСтаж. ОУТ. Код' могут быть указаны только для периодов работы застрахованного лица с 01.01.1996 по 31.12.2001 включительно</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ОУТ) > 0) then
									for $out in $stg/ИС:ЛьготныйСтаж/ИС:ОУТ
										return if ($out/ИС:Код = ('ЗП12А', 'ЗП12Б', 'ЗП12В', 'ЗП12Г', 'ЗП12Д', 'ЗП12Е', 'ЗП12Ж', 'ЗП12З', 'ЗП12И', 'ЗП12К', 'ЗП12Л', 'ЗП12М', 'ЗП12О', 'СЕВ26')) then
											if ($stg/ИС:Период/УТ:С >= xs:date('1996-01-01') and $stg/ИС:Период/УТ:По <= xs:date('2001-12-31')) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($out),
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
<Описание>Значения 27-1, 27-2, 27-3, 27-4, 27-5, 27-6, 27-7, 27-8, 27-9, 27-10, 28-СЕВ элемента 'ЛьготныйСтаж. ОУТ. Код' могут быть указаны только для периодов работы застрахованного лица с 01.01.2002</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ОУТ) > 0) then
									for $out in $stg/ИС:ЛьготныйСтаж/ИС:ОУТ
										return if ($out/ИС:Код = ('27-1', '27-2', '27-3', '27-4', '27-5', '27-6', '27-7', '27-8', '27-9', '27-10', '28-СЕВ')) then
											if ($stg/ИС:Период/УТ:С >= xs:date('2002-01-01')) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($out),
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
<Описание>Значения 28-ОС, 28-ПЖ элемента 'ЛьготныйСтаж. ОУТ. Код' могут быть указаны только для периодов работы застрахованного лица с 01.01.2002 по 31.12.2008 включительно</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ОУТ) > 0) then
									for $out in $stg/ИС:ЛьготныйСтаж/ИС:ОУТ
										return if ($out/ИС:Код = ('28-ОС', '28-ПЖ')) then
											if ($stg/ИС:Период/УТ:С >= xs:date('2002-01-01') and $stg/ИС:Период/УТ:По <= xs:date('2008-12-31')) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($out),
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
<Описание>Значения 27-ОС, 27-ПЖ элемента 'ЛьготныйСтаж. ОУТ. Код' могут быть указаны только для периодов работы застрахованного лица с 01.01.2009</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ОУТ) > 0) then
									for $out in $stg/ИС:ЛьготныйСтаж/ИС:ОУТ
										return if ($out/ИС:Код = ('27-ОС', '27-ПЖ')) then
											if ($stg/ИС:Период/УТ:С >= xs:date('2009-01-01')) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($out),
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
<Описание>При значении 'ЛьготныйСтаж. ОУТ. Код' ЗП12А, ЗП12Б, 27-1 или 27-2 значение элемента 'ЛьготныйСтаж. ОУТ. Позиция списка' должно быть указано в соответствии со Списками N 1 и N 2 производств, работ, профессий, должностей и показателей, дающих право на льготное пенсионное обеспечение</Описание>
<РезультатЗапроса>
{
local:getResult(
					if (count($codePosition) > 0) then
						let $curDict := doc($dictFile)//КВАФ:Справочники/КВАФ:Справочник[@Код = 'Коды позиций списка']
						let $codes := for $key in $curDict/КВАФ:Ключ/КВАФ:Ключ return upper-case(data($key/@Код))
						for $code in $codePosition
							return if ($code/parent::*/ИС:Код = ('ЗП12А', 'ЗП12Б', '27-1', '27-2')) then
								if (upper-case($code) = $codes) then ()
								else
									let $fio := local:dynamic-path($code/ancestor::*[СтажевыйПериод], $pathToFIOContainer)
									let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
									let $restOfSteps := substring-after($pathToSnilsContainer, '/')
									let $snils := for $child in ($code/ancestor::*[СтажевыйПериод]/*[local:name-test(name(), $nextStep)], $code/ancestor::*[СтажевыйПериод]/@*[local:name-test(name(), substring-after($nextStep, '@'))])
													return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
													else $child
									return local:result(
										local:nodePosition($code),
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

