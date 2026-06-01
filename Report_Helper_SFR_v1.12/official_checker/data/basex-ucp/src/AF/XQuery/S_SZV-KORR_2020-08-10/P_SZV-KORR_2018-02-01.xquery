declare default element namespace 'http://пф.рф/СЗВ-КОРР/2020-08-10';
declare namespace УТ = "http://пф.рф/УТ/2017-08-21";
declare namespace АФ = "http://пф.рф/АФ/2017-08-21";
declare namespace ВС = "http://пф.рф/ВС/типы/2017-10-23";
declare namespace ИС = "http://пф.рф/ВС/ИС/2020-08-10";
declare namespace РВ = "http://пф.рф/ВС/РВ/типы/2017-12-27";
declare namespace КВАФ = "http://пф.рф/АФ";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare variable $odv:=$root/ОДВ-1;
declare variable $szv:=$root/СЗВ-КОРР;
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
<БлокПроверок ID="ВС.СЗВ-КОРР_2018-02-01.1" name="Блок проверок формата документа Данные о корректировке сведений, учтенных на индивидуальном лицевом счету застрахованного лица от 2018-02-01">
<Проверка ID="1">
<Описание>Если 'Год отчетного периода, за который корректируются данные' формы СЗВ-КОРР 2017 и больше и графа 9 раздела 6 'Сведениях о периодах, засчитываемых в страховой стаж безработным' имеет код БЕЗР, то  в Разделе 6 формы СЗВ-КОРР должны быть заполнены только графы 1 ('Начало периода с'), 2 ('Конец периода по') и 9 ('Сведениях о периодах, засчитываемых в страховой стаж безработным'). Остальные элементы Раздела 6 должны отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						let $year := $s/КорректируемыйПериод/ОтчетныйПериод/Год
						return if ($year >= 2017 and count($s/СтажевыйПериод[КатегорияЗЛ = 'БЕЗР']) > 0) then
							for $stg in $s/СтажевыйПериод[КатегорияЗЛ = 'БЕЗР']
								return if (count($stg/child::*) = 2 and $stg[ИС:Период] and $stg[КатегорияЗЛ]) then ()
								else local:result(
										local:nodePosition($stg),
										'',
										'СНИЛС, ФИО',
										concat($s/ЗЛ/СНИЛС, ', ', local:getFIO($s/ЗЛ/ФИО))
									)
						else
							 ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Если 'Год отчетного периода, за который корректируются данные' формы СЗВ-КОРР 2017 и больше и корректируемый стажевый период имеет код БЕЗР, то не может быть указана дата увольнения 31.12</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						let $year := $s/КорректируемыйПериод/ОтчетныйПериод/Год
						return if ($year >= 2017 and count($s/СтажевыйПериод[КатегорияЗЛ = 'БЕЗР' and month-from-date(ИС:Период/УТ:По) = 12 and day-from-date(ИС:Период/УТ:По) = 31]) > 0) then
								if (not($s[ДатаУвольнения])) then ()
								else local:result(
										local:nodePosition($s),
										'',
										'СНИЛС, ФИО',
										concat($s/ЗЛ/СНИЛС, ', ', local:getFIO($s/ЗЛ/ФИО))
									)
						else
							 ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>Поле 'Сведения об увольнении застрахованного лица' должно иметь значение 31.12.ХХХХ, где ХХХХ – год отчетного периода, за который корректируются сведения, если дата увольнения застрахованного лица 31.12.ХХХХ; в остальных случаях поле не заполняется</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv						
						let $date := local:createDate($s/КорректируемыйПериод/ОтчетныйПериод/Год, 12, 31)
						return if ($s[ДатаУвольнения]) then
							if ($s/ДатаУвольнения = $date) then ()
							else local:result(
								local:nodePosition($s),
								'',
								'СНИЛС, ФИО',
								concat($s/ЗЛ/СНИЛС, ', ', local:getFIO($s/ЗЛ/ФИО))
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
									concat($s/ЗЛ/СНИЛС, ', ', local:getFIO($s/ЗЛ/ФИО))
								)
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>Поле 'Код категории застрахованного лица' раздела 3 формы СЗВ-КОРР заполняется только если 'Год отчетного периода, за который корректируются данные' формы СЗВ-КОРР не больше 2016 года (за исключением формы с типом 'Особая')</Описание>
<РезультатЗапроса>
{
local:getResult(
					if (count($szv[Тип != 2]) > 0) then
						for $s in $szv[Тип != 2]
							return if (not(local:notExistsOrEmpty($s/ДанныеЗЛ/Категория))) then
								if ($s/КорректируемыйПериод/ОтчетныйПериод/Год <= 2016) then ()
								else local:result(
										local:nodePosition($s/ДанныеЗЛ/Категория),
										'',
										'СНИЛС, ФИО',
										concat($s/ЗЛ/СНИЛС, ', ', local:getFIO($s/ЗЛ/ФИО))
									)
							else ()
					else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>Значение 'БЕЗР' может быть указано в графе 9 раздела 6 формы СЗВ-КОРР только если 'Год отчетного периода, за который корректируются данные' имеет значение 2017 или позже</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						let $year := $s/КорректируемыйПериод/ОтчетныйПериод/Год
						for $stg in $s/СтажевыйПериод
							return if ($stg[КатегорияЗЛ]) then
								if ($year >= 2017) then ()
								else local:result(
										local:nodePosition($stg/КатегорияЗЛ),
										'',
										'СНИЛС, ФИО',
										concat($s/ЗЛ/СНИЛС, ', ', local:getFIO($s/ЗЛ/ФИО))
									)
							else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="7">
<Описание>Значение 'БЕЗР' не должно быть указано в графе 1 раздела 3 формы СЗВ-КОРР, если 'Год отчетного периода, за который корректируются данные' имеет значение 2017 или позже (за отчетные периоды до 2017 года код БЕЗР может быть указан только в графе 1 Раздела 3 формы СЗВ-КОРР)</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if ($s/КорректируемыйПериод/ОтчетныйПериод/Год >= 2017) then
							if (local:notExistsOrEmpty($s/ДанныеЗЛ/Категория) or $s/ДанныеЗЛ/Категория != 'БЕЗР') then ()
							else local:result(
									local:nodePosition($s/ДанныеЗЛ/Категория),
									'',
									'СНИЛС, ФИО',
									concat($s/ЗЛ/СНИЛС, ', ', local:getFIO($s/ЗЛ/ФИО))
								)
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>

