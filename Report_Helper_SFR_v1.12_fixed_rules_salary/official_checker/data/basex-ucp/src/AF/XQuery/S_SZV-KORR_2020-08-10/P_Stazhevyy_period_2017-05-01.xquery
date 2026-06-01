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
<БлокПроверок ID="ВСЗЛ.СТАЖ_2017-05-01.1" name="Проверки блока Стажевый период, применяемые с 01.05.2017">
<Проверка ID="1">
<Описание>Значение элемента 'Период. С' последующего блока 'СтажевыйПериод' должно быть больше значения элемента 'Период. По' предыдущего блока 'СтажевыйПериод', если ни в предыдущем, ни в последующем блоках в элементе 'СтажевыйПериод. ЛьготныйСтаж. ДопСведенияИС' не указано ни одно из значений 'ДОГОВОР', 'НЕОПЛДОГ', 'НЕОПЛАВТ', 'ЗГДС', 'ЗГД', 'ЗГГС', 'ЗМС' или 'ЗМД'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							let $idxSeq := for $stg in $s/СтажевыйПериод where count($stg//ИС:ДопСведенияИС) = 0 or $stg//ИС:ДопСведенияИС[not(. = ('ДОГОВОР', 'НЕОПЛДОГ', 'НЕОПЛАВТ', 'ЗГДС', 'ЗГД', 'ЗГГС', 'ЗМС', 'ЗМД'))] return local:nodeIndex($s/СтажевыйПериод, $stg)
							for $stg in $s/СтажевыйПериод
								let $pos := local:nodeIndex($s/СтажевыйПериод, $stg)
								return if ($pos != -1) then
									if ($pos = $idxSeq and ($pos - 1) = $idxSeq) then
										if ($stg/ИС:Период/УТ:С <= $s/СтажевыйПериод[$pos - 1]/ИС:Период/УТ:По) then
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
									else ()
								else ()
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Суммарное фактически отработанное время, равное сумме периодов из блоков 'СтажевыйПериод', без значений 'ДОГОВОР', 'НЕОПЛДОГ', 'НЕОПЛАВТ', 'ЗГДС', 'ЗГД', 'ЗГГС', 'ЗМС', 'ЗМД' элемента 'СтажевыйПериод. ЛьготныйСтаж. ДопСведенияИС', не должно превышать календарный период, определяемый элементами 'Период. С' из первого блока 'СтажевыйПериод' без значений 'ДОГОВОР', 'НЕОПЛДОГ', 'НЕОПЛАВТ', 'ЗГДС', 'ЗГД', 'ЗГГС', 'ЗМС', 'ЗМД' и 'Период. По' из последнего блока 'СтажевыйПериод' без значений 'ДОГОВОР', 'НЕОПЛДОГ', 'НЕОПЛАВТ', 'ЗГДС', 'ЗГД', 'ЗГГС', 'ЗМС', 'ЗМД' элемента 'СтажевыйПериод. ЛьготныйСтаж. ДопСведенияИС'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/СтажевыйПериод) > 0) then
							let $stgSeq := for $stg in $s/СтажевыйПериод where count($stg//ИС:ДопСведенияИС) = 0 or $stg//ИС:ДопСведенияИС[not(. = ('ДОГОВОР', 'НЕОПЛДОГ', 'НЕОПЛАВТ', 'ЗГДС', 'ЗГД', 'ЗГГС', 'ЗМС', 'ЗМД'))] return $stg
							return if (count($stgSeq) > 0) then
								let $db := xs:date($stgSeq[1]/ИС:Период/УТ:С)
								let $de := xs:date($stgSeq[last()]/ИС:Период/УТ:По)
								let $days := sum(
									for $stg in $stgSeq
										return days-from-duration(xs:date($stg/ИС:Период/УТ:По) - xs:date($stg/ИС:Период/УТ:С))
								)
								return if (days-from-duration($de - $db) >= $days) then ()
								else
									let $fio := local:dynamic-path($stgSeq[1]/parent::*, $pathToFIOContainer)
									let $nextStep := local:substring-before-if-contains($pathToSnilsContainer, '/')
									let $restOfSteps := substring-after($pathToSnilsContainer, '/')
									let $snils := for $child in ($stgSeq[1]/parent::*/*[local:name-test(name(), $nextStep)], $stgSeq[1]/parent::*/@*[local:name-test(name(), substring-after($nextStep, '@'))])
													return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
													else $child
									return local:result(
										local:nodePosition($stgSeq[1]),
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

