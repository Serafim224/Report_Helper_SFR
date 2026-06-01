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
<БлокПроверок ID="ВСЗЛ.ИС.1" name="Блок проверок Исчисляемый стаж">
<Проверка ID="2">
<Описание>Блок 'ЛьготныйСтаж. ИС' не может быть пустым: должен присутствовать хотя бы один из входящих в него элементов или блоков</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ИС) > 0) then
									for $is in $stg/ИС:ЛьготныйСтаж/ИС:ИС
										return if (count($is/child::*) = 0) then
											let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
											let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
											let $restOfSteps := substring-after($pathToSnilsContainer, '/')
											let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
															return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
															else $child
											return local:result(
												local:nodePosition($is),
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
<Описание>Если блок 'ЛьготныйСтаж. ИС. ВыработкаКалендарная' указан, а блок 'ЛьготныйСтаж. ИС. ВыработкаВчасах' отсутствует, должно выполняться одно из условий:
		- присутствует блок 'ЛьготныйСтаж. ТУ' (при отсутствии элемента 'ЛьготныйСтаж. ТУ. Коэффициент');
		- присутствует блок 'ЛьготныйСтаж. ОУТ';
		- указано значение ЛЕПРО или УИК104 элемента 'Основание' в текущем блоке 'ЛьготныйСтаж. ИС'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж) > 0) then
									for $l in $stg/ИС:ЛьготныйСтаж
										return if (not(local:notExistsOrEmpty($l/ИС:ИС/ВС:ВыработкаКалендарная)) and local:notExistsOrEmpty($l/ИС:ИС/ВС:ВыработкаВчасах)) then
											let $cond1 := if (not(local:notExistsOrEmpty($l/ИС:ТУ)) and local:notExistsOrEmpty($l/ИС:ТУ/ИС:Коэффициент)) then true() else false()
											let $cond2 := if (not(local:notExistsOrEmpty($l/ИС:ОУТ))) then true() else false()
											let $cond3 := if (not(local:notExistsOrEmpty($l/ИС:ИС/ИС:Основание)) and $l/ИС:ИС/ИС:Основание = ('ЛЕПРО', 'УИК104')) then true() else false()
											return if ($cond1 or $cond2 or $cond3) then ()
											else
												let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
												let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
												let $restOfSteps := substring-after($pathToSnilsContainer, '/')
												let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
																return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
																else $child
												return local:result(
													local:nodePosition($l/ИС:ИС),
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
<Описание>Элемент 'ЛьготныйСтаж. ИС. Основание' должен быть указан</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							for $stg in $s/СтажевыйПериод
								return if (count($stg/ИС:ЛьготныйСтаж/ИС:ИС) > 0) then
									for $is in $stg/ИС:ЛьготныйСтаж/ИС:ИС
										return if (not(local:notExistsOrEmpty($is/ИС:Основание))) then ()
										else
											let $fio := local:dynamic-path($stg/parent::*, $pathToFIOContainer)
											let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
											let $restOfSteps := substring-after($pathToSnilsContainer, '/')
											let $snils := for $child in ($stg/parent::*/*[local:name-test(name(), $nextStep)], $stg/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
															return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
															else $child
											return local:result(
												local:nodePosition($is),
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
</БлокПроверок>

