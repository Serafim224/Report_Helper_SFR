declare default element namespace 'http://пф.рф/СЗВ-СТАЖ/2020-08-10';
declare namespace УТ = "http://пф.рф/УТ/2017-08-21";
declare namespace АФ = "http://пф.рф/АФ/2017-08-21";
declare namespace ВС = "http://пф.рф/ВС/типы/2017-10-23";
declare namespace ИС = "http://пф.рф/ВС/ИС/2020-08-10";
declare namespace КВАФ = "http://пф.рф/АФ";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare variable $odv:=$root/ОДВ-1;
declare variable $szv:=$root/СЗВ-СТАЖ;
declare variable $curdate:=$root/ОДВ-1/ДатаЗаполнения;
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

				let $result := if (not(exists($val)) or local:all-whitespace(string($val))) then local:result('0','','','') else number($val)
				return $result
			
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
declare function local:createDate($year as xs:anyAtomicType?, $month as xs:anyAtomicType?, $day as xs:anyAtomicType?) as xs:date
{

				xs:date(format-number(number($year),'0000')||'-'||format-number(number($month),'00')||'-'||format-number(number($day),'00'))
			
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
<БлокПроверок ID="ВС.СЗВ-СТАЖ.1" name="Блок проверок документа Сведения о страховом стаже застрахованного лица">
<Проверка ID="1">
<Описание>Первый абзац раздела 4 'Страховые взносы на обязательное пенсионное страхование за период, указанный в графе 'Периоды работы', начислен:' должен быть заполнен, если значение поля 'Тип сведений' формы СЗВ-СТАЖ - 'Назначение пенсии'</Описание>
<РезультатЗапроса>
{
local:getResult(
					if ($szv/Тип = 2) then
						if (not(local:notExistsOrEmpty($szv/СВ/НачисленыНаОПС))) then ()
						else local:result(local:nodePosition($szv),'','','')
					else ()
				)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Если значение поля 'Тип сведений' отлично от 'Назначение пенсии', разделы 4 'Сведения о начисленных страховых взносах на обязательное пенсионное страхование' и 5 'Сведения об уплаченных пенсионных взносах в соответствии с пенсионными договорами досрочного негосударственного пенсионного обеспечения' должны отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(
					if ($szv/Тип != 2) then
						if (not(exists($szv/СВ)) and count($szv/Уплата) = 0) then ()
						else local:result(local:nodePosition($szv),'','','')
					else ()
				)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>Значение, указанное в поле 'Количество застрахованных лиц, на которых представлены сведения СЗВ-СТАЖ, чел.' формы ОДВ-1, должно соответствовать количеству застрахованных лиц, указанных в блоке 'Сведения о периодах работы застрахованных лиц' раздела 3 формы СЗВ-СТАЖ</Описание>
<РезультатЗапроса>
{
local:getResult(
					if ($odv/КоличествоЗЛ = count($szv/ЗЛ)) then ()
					else local:result(
							local:nodePosition($odv/КоличествоЗЛ),
							concat('В ОДВ-1: ', $odv/КоличествоЗЛ, '; количество по СЗВ-СТАЖ: ', count($szv/ЗЛ)),
							'',
							''
						)
				)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>Поле 'Сведения об увольнении застрахованного лица' должно иметь значение 31.12.ХХХХ, где ХХХХ – год отчетного периода, если дата увольнения застрахованного лица 31.12.ХХХХ, в остальных случаях поле не заполняется</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $zl in $szv/ЗЛ
						return if (local:notExistsOrEmpty($zl/ДатаУвольнения) or local:createDate($szv/ОтчетныйПериод/Год, 12, 31) = $zl/ДатаУвольнения) then ()
						else
							local:result(
								local:nodePosition(if (not(local:notExistsOrEmpty($zl/ДатаУвольнения))) then $zl/ДатаУвольнения else $zl),
								'',
								'СНИЛС, ФИО',
								concat($zl/СНИЛС, ', ', local:getFIO($zl/ФИО))
							)
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>В форме СЗВ-СТАЖ с типом 'Назначение пенсии' период, образованный полями 'Дата начала периода' и 'Дата конца периода' раздела 5 формы СЗВ-СТАЖ, должен входить в периоды, образованные датами 'Дата начала периода работы' и 'Дата окончания периода работы' раздела 3 формы СЗВ-СТАЖ</Описание>
<РезультатЗапроса>
{
local:getResult(
					if ($szv/Тип = 2 and count($szv/Уплата) > 0) then
						let $startPay := $szv/Уплата[1]/Период/УТ:С
						let $endPay := $szv/Уплата[last()]/Период/УТ:По
						let $startStg := min(for $d in $szv/ЗЛ/СтажевыйПериод/ИС:Период/УТ:С return xs:date($d))
						let $endStg := max(for $d in $szv/ЗЛ/СтажевыйПериод/ИС:Период/УТ:По return xs:date($d))
						return if ($startPay >= $startStg and $endPay <= $endStg) then ()
						else local:result(local:nodePosition($szv),'','','')
					else ()
				)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>В форме СЗВ-СТАЖ с типом сведений 'Назначение пенсии' 'Дата начала периода' раздела 5 формы СЗВ-СТАЖ не должна быть позже 'Дата конца периода' раздела 5 формы СЗВ-СТАЖ</Описание>
<РезультатЗапроса>
{
local:getResult(
					if ($szv/Тип = 2 and count($szv/Уплата) > 0) then
						for $payment in $szv/Уплата
							return if ($payment/Период/УТ:С <= $payment/Период/УТ:По) then ()
							else local:result(local:nodePosition($payment),'','','')
					else ()
				)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="7">
<Описание>Если в форме СЗВ-СТАЖ значение поля 'Тип сведений' - 'Дополняющая' или 'Назначение пенсии', раздел 5 ОДВ-1 должен отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(
					if ($szv/Тип = (1, 2)) then
						if (count($odv/ОснованияДНП) = 0) then ()
						else
							for $c in $odv/ОснованияДНП
								return local:result(local:nodePosition($c),'','','')
					else ()
				)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="8">
<Описание>Сведения об увольнении застрахованного лица могут быть указаны, только если окончание периода работы застрахованного лица (графа 'Период работы по дд.мм.гггг') приходится на 31 декабря</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $zl in $szv/ЗЛ
						return if (not(local:notExistsOrEmpty($zl/ДатаУвольнения))) then
							let $maxEndStg := max(for $d in $zl/СтажевыйПериод/ИС:Период/УТ:По return xs:date($d))
							return if (day-from-date($maxEndStg) = 31 and month-from-date($maxEndStg) = 12) then ()
							else local:result(
								local:nodePosition($zl/ДатаУвольнения),
								'Элемент ДатаУвольнения должен отсутствовать',
								'СНИЛС, ФИО',
								concat($zl/СНИЛС, ', ', local:getFIO($zl/ФИО))
							)
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="9">
<Описание>Для форм СЗВ-СТАЖ с типом "Исходная" и "Дополняющая" Дата окончания стажевого периода застрахованного лица не должна быть больше Даты заполнения документа</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $date := $odv/ДатаЗаполнения
					return if ($szv/Тип = (0, 1)) then
						for $zl in $szv/ЗЛ
							for $stg in $zl/СтажевыйПериод
								return if ($stg/ИС:Период/УТ:По <= $date) then ()
								else local:result(
									local:nodePosition($stg/ИС:Период/УТ:По),
									'',
									'СНИЛС, ФИО',
									concat($zl/СНИЛС, ', ', local:getFIO($zl/ФИО))
								)
											else ()
				)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="10">
<Описание>Период, образованный датами 'СтажевыйПериод. Период. С' и 'СтажевыйПериод. Период. По' раздела, содержащего сведения о периодах работы застрахованного лица, должен входить в период, за который подаются сведения</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $rp := $szv/ОтчетныйПериод 
					let $months := local:getMonthSequenceFromReportPeriod(if ($rp/Код = '') then 0 else $rp/Код, $rp/Год) 
					for $s at $sCount in $szv/ЗЛ 
						return if (count($s/СтажевыйПериод) > 0) then 
							for $stg at $stgCount in $s/СтажевыйПериод 
								for $date at $dateCount in $stg/ИС:Период/child::* 
									return if (year-from-date($date) = $rp/Год and month-from-date($date) = $months) then () 
									else local:result(
									concat('/ЭДПФР/СЗВ-СТАЖ/ЗЛ[',$sCount,']/СтажевыйПериод[', $stgCount,']/',prefix-from-QName(node-name($stg/ИС:Период)),':Период/',prefix-from-QName(node-name($stg/ИС:Период/УТ:С)),':', if ($dateCount = 1) then 'С' else 'По'),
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

