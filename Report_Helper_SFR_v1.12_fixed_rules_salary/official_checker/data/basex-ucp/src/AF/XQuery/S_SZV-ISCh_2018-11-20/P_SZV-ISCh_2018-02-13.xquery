declare default element namespace 'http://пф.рф/ВС/СЗВ-ИСХ/2018-11-20';
declare namespace УТ = "http://пф.рф/УТ/2017-08-21";
declare namespace АФ = "http://пф.рф/АФ/2017-08-21";
declare namespace ВС = "http://пф.рф/ВС/типы/2017-10-23";
declare namespace ИС = "http://пф.рф/ВС/ИС/типы/2018-11-20";
declare namespace РВ = "http://пф.рф/ВС/РВ/типы/2017-12-27";
declare namespace КВАФ = "http://пф.рф/АФ";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare variable $odv:=$root/ОДВ-1;
declare variable $szv:=$root/СЗВ-ИСХ;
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
declare function local:numberNaN($val) as xs:double
{

				let $result := if (not(exists($val)) or local:all-whitespace(string($val))) then local:result('0','','','') else number($val)
				return $result
			
};
declare function local:getLastMonthSequenceFromReportPeriod($code as xs:integer, $year as xs:integer) as xs:anyAtomicType*
{

				if ($year >= 2011 and $year <= 2013) then
					if ($code = 1) then ('Янв', 'Фев', 'Мрт')
					else if ($code = 2) then ('Апр', 'Май', 'Июн')
					else if ($code = 3) then ('Июл', 'Авг', 'Сен')
					else ('Окт', 'Нбр', 'Дек')
				else
					if ($year >= 2014 and $year <= 2016) then
						if ($code = 3) then ('Янв', 'Фев', 'Мрт')
						else if ($code = 6) then ('Апр', 'Май', 'Июн')
						else if ($code = 9) then ('Июл', 'Авг', 'Сен')
						else if ($code = 0) then ('Окт', 'Нбр', 'Дек')
						else ('Окт', 'Нбр', 'Дек')
					else
						('Окт', 'Нбр', 'Дек')
			
};
declare function local:getFIO($fio) as xs:string
{

				concat($fio/УТ:Фамилия, ' ', $fio/УТ:Имя, if (local:isEmpty($fio/УТ:Отчество)) then '' else concat(' ', $fio/УТ:Отчество))
			
};
declare function local:createDate($year as xs:anyAtomicType?, $month as xs:anyAtomicType?, $day as xs:anyAtomicType?) as xs:date
{

				xs:date(format-number(number($year),'0000')||'-'||format-number(number($month),'00')||'-'||format-number(number($day),'00'))
			
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
<БлокПроверок ID="ВС.СЗВ-ИСХ_2018-02-13.1" name="Блок проверок документа Сведения о заработке (вознаграждении) доходе, сумме выплат и иных вознаграждений, начисленных и уплаченных страховых взносах, о периодах трудовой и иной деятельности, засчитываемых в страховой стаж застрахованного лица, применяемые с 13.02.2018">
<Проверка ID="2">
<Описание>В форме СЗВ-ИСХ, в разделе 4 один и тот же месяц может быть указан более одного раза только при условии наличия различных кодов категории застрахованного лица и только за отчетные периоды с 2010 по 2016 гг. включительно. При этом графа "Код категории" в строке ИТОГО не заполняется</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if ($s[Выплаты] and count($s/Выплаты/Период) > 1) then
							for $p in $s/Выплаты/Период
								return if (count($s/Выплаты/Период[Месяц = $p/Месяц]) > 1) then
									if (count($s/Выплаты/Период[Месяц = $p/Месяц]) = count(distinct-values($s/Выплаты/Период[Месяц = $p/Месяц]/Категория)) and
										(xs:integer($s/ОтчетныйПериод/Год) >= 2010 and xs:integer($s/ОтчетныйПериод/Год) <= 2016) and
										not($s/Выплаты/Всего[Категория])) then ()
									else
										local:result(
											local:nodePosition($s),
											'',
											'СНИЛС, ФИО',
											concat($s/СНИЛС, ', ', local:getFIO($s/ФИО))
										)
								else ()
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>Сведения на застрахованных лиц, признанных в установленном законодательством Российской Федерации порядке безработными (код 'БЕЗР') должны быть представлены отдельной формой СЗВ-ИСХ</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if ($s[Выплаты] and $s/Выплаты/descendant::Категория[. = 'БЕЗР']) then
							if (count($s/Выплаты/descendant::Категория[. = 'БЕЗР']) = count($s/Выплаты/descendant::Категория)) then ()
							else
								for $c in $s/Выплаты/descendant::Категория[not(. = 'БЕЗР')]
									return local:result(
											local:nodePosition($c),
											'',
											'СНИЛС, ФИО',
											concat($s/СНИЛС, ', ', local:getFIO($s/ФИО))
										)
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>Сведения об увольнении застрахованного лица могут быть указаны, только если окончание периода работы застрахованного лица (графа 'Конец периода по (дд.мм.гггг)') приходится на 31 декабря</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if ($s[ДатаУвольнения]) then
							if (count($s/СтажевыйПериод[month-from-date(ИС:Период/УТ:По) = 12 and day-from-date(ИС:Период/УТ:По) = 31]) > 0) then ()
							else
								local:result(
									local:nodePosition($s),
									'',
									'СНИЛС, ФИО',
									concat($s/СНИЛС, ', ', local:getFIO($s/ФИО))
								)
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>Поле 'Сведения об увольнении застрахованного лица' должно иметь значение 31.12.ХХХХ, где ХХХХ – год отчетного периода, если дата увольнения застрахованного лица 31.12.ХХХХ, в остальных случаях поле не заполняется</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv						
						let $date := local:createDate($s/ОтчетныйПериод/Год, 12, 31)
						return if ($s[ДатаУвольнения]) then
							if ($s/ДатаУвольнения = $date) then ()
							else local:result(
								local:nodePosition($s),
								'',
								'СНИЛС, ФИО',
								concat($s/СНИЛС, ', ', local:getFIO($s/ФИО))
							)
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>

