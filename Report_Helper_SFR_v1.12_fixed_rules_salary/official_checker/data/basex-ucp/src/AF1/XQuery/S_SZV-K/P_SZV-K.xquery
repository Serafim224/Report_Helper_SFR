declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $inputList:=$root/ПачкаВходящихДокументов/ВХОДЯЩАЯ_ОПИСЬ;
declare variable $conv:=$root/ПачкаВходящихДокументов/КОНВЕРТАЦИЯ;
declare variable $fio:=$root/ПачкаВходящихДокументов/КОНВЕРТАЦИЯ/ФИО;
declare variable $snils:=$root/ПачкаВходящихДокументов/КОНВЕРТАЦИЯ/СтраховойНомер;
declare function local:nodeIndex($nodes as node()*, $nodeToFind as node()) as xs:integer
{
for $seq in (1 to count($nodes)) return $seq[$nodes[$seq] is $nodeToFind]
};
declare function local:nodePosition($node as node()?) as node()
{

				element {xs:QName("Результат")} {
					string-join(
						for $ancestor in $node/ancestor-or-self::*
						let $sibsOfSameName := $ancestor/preceding-sibling::*[name() = name($ancestor)]
						let $followingSibling := $ancestor/following-sibling::*[name() = name($ancestor)]
						return
							concat(
								name($ancestor),
								if (count($sibsOfSameName) = 0 and count($followingSibling) = 0)
								then ''
								else concat('[', count($sibsOfSameName) + 1, ']')
					), '/')
				}
};
declare function local:replacePathWithPrefixes($path as xs:string?, $namespaces as xs:string*, $prefixes as xs:string*) as xs:string?
{
if (count($namespaces) > 0) then local:replacePathWithPrefixes( replace($path, local:escape-for-regex($namespaces[1]), if (local:all-whitespace($prefixes[1])) then '' else concat($prefixes[1], ':')), $namespaces[position() > 1], $prefixes[position() > 1]) else $path
};
declare function local:escape-for-regex($arg as xs:string?) as xs:string
{
replace($arg, '(\.|\[|\]|\\|\||\-|\^|\$|\?|\*|\+|\{|\}|\(|\))','\\$1')
};
declare function local:result($path as xs:string, $expected as xs:anyAtomicType, $objectName as xs:string, $objectValue as xs:anyAtomicType) as node()
{
if ($path = '0') then element {xs:QName("Результат")} { $path } else element {xs:QName("Результат")} { element {xs:QName("ПутьДоЭлемента")} { $path }, element {xs:QName("ОжидаемоеЗначение")} { $expected }, element {xs:QName("Объект")} { element {xs:QName("Наименование")} { $objectName }, element {xs:QName("Значение")} { $objectValue } } }
};
declare function local:all-whitespace($arg as xs:string?) as xs:boolean
{
normalize-space($arg) = ''
};
declare function local:ddmmyyyy-to-date($dateString as xs:string?) as xs:date?
{
if (empty($dateString)) then () else if (not(matches($dateString,'^\D*(\d{2})\D*(\d{2})\D*(\d{4})\D*$'))) then () else xs:date(replace($dateString,'^\D*(\d{2})\D*(\d{2})\D*(\d{4})\D*$','$3-$2-$1'))
};
declare function local:normalize-date($arg as xs:string?) as xs:date?
{

let $var1 := replace($arg, "(\d{2})\.(\d{2})\.(\d{4})", "$3-$2-$1")
let $var2 := xs:date($var1)
return $var2

};
declare function local:isEmpty($element) as xs:boolean
{
local:all-whitespace(string($element))
};
declare function local:notExistsOrEmpty($element) as xs:boolean
{
not(exists($element)) or local:isEmpty($element)
};
declare function local:valueInSequence($value as xs:anyAtomicType?, $seq as xs:anyAtomicType*) as xs:boolean
{
$value = $seq
};
declare function local:daysCount($years as xs:integer, $months as xs:integer, $days as xs:integer) as xs:integer
{
(($years * 12) + $months) * 29 + $days
};
declare function local:numberNaN($val) as xs:double
{
let $result := if (not(exists($val)) or $val='') then local:result('0','','','') else number($val) return $result
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
declare function local:getFIO($fio) as xs:string
{

				concat($fio/Фамилия, ' ', $fio/Имя, if (local:isEmpty($fio/Отчество)) then '' else concat(' ', $fio/Отчество))
			
};
<БлокПроверок ID="ВСЗЛ.СЗВ-К.1" name="Блок проверок СЗВ-К">
<БлокПроверок ID="1" name="Блок проверок Стаж до регистрации">
<Проверка ID="1">
<Описание>Значение элемента 'Количество' должно быть больше 0</Описание>
<РезультатЗапроса>
{
local:getResult(for $c in $conv return if (count($c/СтажДоРегистрации) > 0) then if ($c/СтажДоРегистрации/Количество > 0) then () else 
						local:result(local:nodePosition($c/СтажДоРегистрации),'','СНИЛС, ФИО',concat($c/СтраховойНомер, ', ', local:getFIO($c/ФИО)))		
						 else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Блоков 'Период деятельности' должно быть столько, сколько указано элементом 'Количество'</Описание>
<РезультатЗапроса>
{
local:getResult(for $c in $conv return if (count($c/СтажДоРегистрации) > 0) then if ($c/СтажДоРегистрации/Количество = count($c/СтажДоРегистрации//ПериодДеятельности)) then () else 
						local:result(local:nodePosition($c/СтажДоРегистрации/Количество),'','СНИЛС, ФИО',concat($c/СтраховойНомер, ', ', local:getFIO($c/ФИО))) else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
</БлокПроверок>
<БлокПроверок ID="2" name="Блок проверок Период деятельности">
<Проверка ID="1">
<Описание>При значениях 'РАБОТА', 'ДВСТО', 'СЛУЖБА', 'РАБЗАГР', 'СЛПРИЗ', 'ТДКРЫМ',  'ИПКРЫМ', 'ДОГКРЫМ', 'ТДДЛ', 'ТДУЗХ', 'ДОГИП', 'ТДДЛ-КОМИС', 'ТДУЗХ-КОМИС', 'ДОГИП-КОМИС' или 'РАБОТА-КОМИС'   элемента 'Вид деятельности' 'Наименование организации' должно быть указано</Описание>
<РезультатЗапроса>
{
local:getResult(for $c in $conv return if (count($c/СтажДоРегистрации) > 0) then for $stag in $c/СтажДоРегистрации/ПериодДеятельности return if (local:valueInSequence($stag/ВидДеятельности, ('РАБОТА', 'ДВСТО', 'СЛУЖБА', 'РАБЗАГР', 'СЛПРИЗ', 'ТДКРЫМ',  'ИПКРЫМ', 'ДОГКРЫМ', 'ТДДЛ', 'ТДУЗХ', 'ДОГИП', 'ТДДЛ-КОМИС', 'ТДУЗХ-КОМИС', 'ДОГИП-КОМИС', 'РАБОТА-КОМИС'))) then if (not(local:notExistsOrEmpty($stag/НаименованиеОрганизации))) then () else 
						local:result(local:nodePosition($stag),'','СНИЛС, ФИО',concat($c/СтраховойНомер, ', ', local:getFIO($c/ФИО)))
						else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>При значении 'СЗВ-К' 'Вида формы' блока 'СЗВ-К' блок 'Все периоды работы' должен быть указан</Описание>
<РезультатЗапроса>
{
local:getResult(for $c in $conv return if ($c/ВидФормы = 'СЗВ-К') then if(count($c/СтажДоРегистрации) > 0) then for $stag in $c/СтажДоРегистрации/ПериодДеятельности return if (not(local:notExistsOrEmpty($stag/ВсеПериодыРаботы))) then () else 
						local:result(local:nodePosition($stag),'','СНИЛС, ФИО',concat($c/СтраховойНомер, ', ', local:getFIO($c/ФИО)))
						else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>При значении 'РАБОТА' элемента 'Вид деятельности' должны быть указаны: блок Особенности учета, элемент 'Особенности учета. Профессия или должность'</Описание>
<РезультатЗапроса>
{
local:getResult(for $c in $conv return if (count($c/СтажДоРегистрации) > 0) then for $stag in $c/СтажДоРегистрации/ПериодДеятельности return if ($stag/ВидДеятельности = 'РАБОТА') then if (count($stag/ВсеПериодыРаботы/ПериодРаботы//ОсобенностиУчета) > 0) then for $s in $stag/ВсеПериодыРаботы/ПериодРаботы//ОсобенностиУчета return if (not(local:notExistsOrEmpty($s/ПрофессияДолжность))) then () else
						local:result(local:nodePosition($s),'','СНИЛС, ФИО',concat($c/СтраховойНомер, ', ', local:getFIO($c/ФИО)))
						else local:result(local:nodePosition($stag),'','СНИЛС, ФИО',concat($c/СтраховойНомер, ', ', local:getFIO($c/ФИО)))
						else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="11">
<Описание>Для блока СЗВ-К: При значениях ВОДОЛАЗ и СЕЗОН элемента ОснованиеИС блока Исчисляемый стаж блока Особенности учета Дата начала периода и Дата конца периода должны находиться в пределах одного календарного года</Описание>
<РезультатЗапроса>
{
local:getResult(for $c in $conv return if ($c/ВидФормы = 'СЗВ-К') then if (count($c/СтажДоРегистрации) > 0) then for $stag in $c/СтажДоРегистрации/ПериодДеятельности return if (count($stag/ВсеПериодыРаботы/ПериодРаботы) > 0) then for $wp in $stag/ВсеПериодыРаботы/ПериодРаботы/ОсновнаяСтрока return if (count($wp/ОсобенностиУчета/ИсчисляемыйСтаж[ОснованиеИС = ('ВОДОЛАЗ', 'СЕЗОН')]) > 0) then if (year-from-date(local:ddmmyyyy-to-date($wp/ДатаНачалаПериода)) = year-from-date(local:ddmmyyyy-to-date($wp/ДатаКонцаПериода))) then () else 
						local:result(local:nodePosition($wp),'','СНИЛС, ФИО',concat($c/СтраховойНомер, ', ', local:getFIO($c/ФИО)))
						else () else () else () else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="12">
<Описание>Для блока СЗВ-К: При значении 28-ПДРК элемента ОснованиеВЛ блока Выслуга лет блока Особенности учета Дата начала периода и Дата конца периода должны находиться в пределах одного календарного года</Описание>
<РезультатЗапроса>
{
local:getResult(for $c in $conv return if ($c/ВидФормы = 'СЗВ-К') then if (count($c/СтажДоРегистрации) > 0) then for $stag in $c/СтажДоРегистрации/ПериодДеятельности return if (count($stag/ВсеПериодыРаботы/ПериодРаботы) > 0) then for $wp in $stag/ВсеПериодыРаботы/ПериодРаботы/ОсновнаяСтрока return if (count($wp/ОсобенностиУчета/ВыслугаЛет[ОснованиеВЛ = '28-ПДРК']) > 0) then if (year-from-date(local:ddmmyyyy-to-date($wp/ДатаНачалаПериода)) = year-from-date(local:ddmmyyyy-to-date($wp/ДатаКонцаПериода))) then () else 
						local:result(local:nodePosition($wp),'','СНИЛС, ФИО',concat($c/СтраховойНомер, ', ', local:getFIO($c/ФИО)))
						else () else () else () else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="13">
<Описание>Для блока СЗВ-К со значением Вида формы СЗВ-К: при значении, отличном от "РАБОТА", "СЛУЖБА", "ДВСТО", "ТДКРЫМ", "ДОГКРЫМ", "ИПКРЫМ", "РАБЗАГР", 'ТДДЛ', 'ТДУЗХ', 'ДОГИП', 'ТДДЛ-КОМИС', 'ТДУЗХ-КОМИС', 'ДОГИП-КОМИС' или 'РАБОТА-КОМИС' элемента Вид деятельности блока Период деятельности должен отсутствовать блок Особенности учета</Описание>
<РезультатЗапроса>
{
local:getResult(for $c in $conv return if ($c/ВидФормы = 'СЗВ-К') then if (count($c/СтажДоРегистрации) > 0 and count($c/СтажДоРегистрации/ПериодДеятельности[not(ВидДеятельности = ('РАБОТА', 'СЛУЖБА', 'ДВСТО', 'ТДКРЫМ', 'ДОГКРЫМ', 'ИПКРЫМ', 'РАБЗАГР', 'ТДДЛ', 'ТДУЗХ', 'ДОГИП', 'ТДДЛ-КОМИС', 'ТДУЗХ-КОМИС', 'ДОГИП-КОМИС', 'РАБОТА-КОМИС'))]) > 0) then for $stag in $c/СтажДоРегистрации/ПериодДеятельности[not(ВидДеятельности = ('РАБОТА', 'СЛУЖБА', 'ДВСТО', 'ТДКРЫМ', 'ДОГКРЫМ', 'ИПКРЫМ', 'РАБЗАГР', 'ТДДЛ', 'ТДУЗХ', 'ДОГИП', 'ТДДЛ-КОМИС', 'ТДУЗХ-КОМИС', 'ДОГИП-КОМИС', 'РАБОТА-КОМИС'))] return if (count($stag/ВсеПериодыРаботы/ПериодРаботы) > 0) then for $wp in $stag/ВсеПериодыРаботы/ПериодРаботы/child::* return if (local:notExistsOrEmpty($wp/ОсобенностиУчета)) then () else
						local:result(local:nodePosition($wp),'','СНИЛС, ФИО',concat($c/СтраховойНомер, ', ', local:getFIO($c/ФИО)))
						else () else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="14">
<Описание>Элемент 'ОснованиеВЛ' блока 'ВыслугаЛет' может принимать значения "27-11ГР", "27-11ВП", "27-12", "28-СП", "27-СП", "28-ПД", "27-ПД", "28-ПДРК", "27-ПДРК", "28-ГД", "27-ГД", "28-СМ", "27-СМ", "28-ГДХР", "27-ГДХР", "28-СМХР", "27-СМХР", "ТВОРЧ15", "ТВОРЧ20", "ТВОРЧ25", "ТВОРЧ30", "САМОЛЕТ", "СПЕЦАВ", "СПАСАВ", "УЧЛЕТ", "ВЫСШПИЛ", "НОРМАПР", "НОРМСП", "РЕАКТИВН", "ЛЕТРАБ", "ЛЕТИСП", "ОПЫТИСП", "ИСПКЛС1", "ИТСИСП", "ИТСМАВ", "ИНСПЕКТ", "27-14", "27-15" только при значении элемента ВидДеятельности, равном "ТДКРЫМ", "ИПКРЫМ", "ДОГКРЫМ", 'ТДДЛ', 'ТДУЗХ', 'ДОГИП', 'ТДДЛ-КОМИС', 'ТДУЗХ-КОМИС',  'ДОГИП-КОМИС' или 'РАБОТА-КОМИС'</Описание>
<РезультатЗапроса>
{

						local:getResult(
							for $c in $conv
								return if ($c/ВидФормы = 'СЗВ-К') then
									if (count($c/СтажДоРегистрации) > 0) then
										for $stag in $c/СтажДоРегистрации/ПериодДеятельности
											return if (count($stag/ВсеПериодыРаботы/ПериодРаботы) > 0) then
												for $wp in $stag/ВсеПериодыРаботы/ПериодРаботы/ОсновнаяСтрока
													return if (count($wp/ОсобенностиУчета/ВыслугаЛет[ОснованиеВЛ = ('27-11ГР', '27-11ВП', '27-12', '28-СП', '27-СП', '28-ПД', '27-ПД', '28-ПДРК', '27-ПДРК', '28-ГД', '27-ГД', '28-СМ', '27-СМ', '28-ГДХР', '27-ГДХР', '28-СМХР', '27-СМХР', 'ТВОРЧ15', 'ТВОРЧ20', 'ТВОРЧ25', 'ТВОРЧ30', 'САМОЛЕТ', 'СПЕЦАВ', 'СПАСАВ', 'УЧЛЕТ', 'ВЫСШПИЛ', 'НОРМАПР', 'НОРМСП', 'РЕАКТИВН', 'ЛЕТРАБ', 'ЛЕТИСП', 'ОПЫТИСП', 'ИСПКЛС1', 'ИТСИСП', 'ИТСМАВ', 'ИНСПЕКТ', '27-14', '27-15')]) > 0) then
														if ($stag/ВидДеятельности = ('ТДКРЫМ', 'ИПКРЫМ', 'ДОГКРЫМ', 'ТДДЛ', 'ТДУЗХ', 'ДОГИП', 'ТДДЛ-КОМИС', 'ТДУЗХ-КОМИС',  'ДОГИП-КОМИС', 'РАБОТА-КОМИС')) then ()
														else
															for $vl in $wp/ОсобенностиУчета/ВыслугаЛет[ОснованиеВЛ = ('27-11ГР', '27-11ВП', '27-12', '28-СП', '27-СП', '28-ПД', '27-ПД', '28-ПДРК', '27-ПДРК', '28-ГД', '27-ГД', '28-СМ', '27-СМ', '28-ГДХР', '27-ГДХР', '28-СМХР', '27-СМХР', 'ТВОРЧ15', 'ТВОРЧ20', 'ТВОРЧ25', 'ТВОРЧ30', 'САМОЛЕТ', 'СПЕЦАВ', 'СПАСАВ', 'УЧЛЕТ', 'ВЫСШПИЛ', 'НОРМАПР', 'НОРМСП', 'РЕАКТИВН', 'ЛЕТРАБ', 'ЛЕТИСП', 'ОПЫТИСП', 'ИСПКЛС1', 'ИТСИСП', 'ИТСМАВ', 'ИНСПЕКТ', '27-14', '27-15')]
																return local:result(local:nodePosition($vl),'','СНИЛС, ФИО',concat($c/СтраховойНомер, ', ', local:getFIO($c/ФИО)))
													else ()	
											else ()
									else ()
								else ()
						)
					}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
<БлокПроверок ID="3" name="Блок проверок Справка о заработке">
</БлокПроверок>
<БлокПроверок ID="4" name="Блок проверок Сведения об акте о завершении правовой обработки">
</БлокПроверок>
<Проверка ID="1">
<Описание>'Дата заполнения' не должна превышать 'Дату составления' пачки документов, указанную в блоке 'Входящая опись'</Описание>
<РезультатЗапроса>
{
local:getResult(let $listDate := $inputList/ДатаСоставления for $c in $conv let $fillDate := $c/ДатаЗаполнения return if (local:ddmmyyyy-to-date($fillDate) <= local:ddmmyyyy-to-date($listDate)) then () else 
					local:result(local:nodePosition($fillDate),'','СНИЛС, ФИО',concat($c/СтраховойНомер, ', ', local:getFIO($c/ФИО))))
					}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="14">
<Описание>В блоке 'Территориальные условия на 31.12.2001' при значении РКС или МКС элемента 'Основание ТУ' элемент 'Коэффициент' должен быть больше нуля</Описание>
<РезультатЗапроса>
{
local:getResult(for $c in $conv return if (not(local:notExistsOrEmpty($c/ТерриториальныеУсловияНа31.12.2001))) then if (local:valueInSequence($c/ТерриториальныеУсловияНа31.12.2001/ОснованиеТУ, ('РКС', 'МКС'))) then if ($c/ТерриториальныеУсловияНа31.12.2001/Коэффициент > 0) then () else 
					local:result(local:nodePosition($c/ТерриториальныеУсловияНа31.12.2001),'','СНИЛС, ФИО',concat($c/СтраховойНомер, ', ', local:getFIO($c/ФИО)))
					 else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="15">
<Описание>В составе блока СЗВ-К: блок 'Выработка календарная': элемент 'Все годы' должен быть больше либо равен 0; в остальных случаях - элемент 'Все годы' должен быть равен 0</Описание>
<РезультатЗапроса>
{
local:getResult(for $c in $conv return if (count($c/СтажДоРегистрации) > 0) then for $stag in $c/СтажДоРегистрации/ПериодДеятельности for $s in $stag/ВсеПериодыРаботы/ПериодРаботы//ВыслугаЛет return if (not(local:notExistsOrEmpty($s/ВыработкаКалендарная))) then if (local:notExistsOrEmpty($s/ВыработкаКалендарная/ВсеГоды)) then 
					local:result(local:nodePosition($s/ВыработкаКалендарная),'','СНИЛС, ФИО',concat($c/СтраховойНомер, ', ', local:getFIO($c/ФИО)))
					 else () else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="18">
<Описание>Указание кодов 'ТДКРЫМ',  'ИПКРЫМ', 'ДОГКРЫМ', 'ТДДЛ', 'ТДУЗХ', 'ДОГИП', 'ТДДЛ-КОМИС', 'ТДУЗХ-КОМИС', 'ДОГИП-КОМИС' или 'РАБОТА-КОМИС' допускается для периодов с 01.01.2002</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $c in $conv return
					for $pd in $c/СтажДоРегистрации/ПериодДеятельности return
						if ($pd/ВидДеятельности = ('ТДКРЫМ', 'ИПКРЫМ', 'ДОГКРЫМ', 'ТДДЛ', 'ТДУЗХ', 'ДОГИП', 'ТДДЛ-КОМИС', 'ТДУЗХ-КОМИС', 'ДОГИП-КОМИС','РАБОТА-КОМИС'))
							then for $p in $pd/ВсеПериодыРаботы/ПериодРаботы
									let $data := $p/ОсновнаяСтрока/ДатаНачалаПериода
									let $d := substring($data,1,2)
									let $m := substring($data,4,2)
									let $y := substring($data,7,4)
									let $my := concat($y,'-',$m,'-',$d)
									let $mydate := xs:date($my)
									let $fdate := xs:date('2002-01-01')
									return if ($mydate < $fdate)
											then local:result(local:nodePosition($data),'','СНИЛС, ФИО',concat($c/СтраховойНомер, ', ', local:getFIO($c/ФИО)))
											else ()
							else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="19">
<Описание>Если 'ВидДеятельности' равен 'ТДКРЫМ' или 'ИПКРЫМ' или 'ДОГКРЫМ', то элемент 'ФактПроживанияКрым' должен быть заполнен</Описание>
<РезультатЗапроса>
{
local:getResult(for $c in $conv return
						for $pd in $c/СтажДоРегистрации/ПериодДеятельности return if ($pd/ВидДеятельности = 'ТДКРЫМ' or $pd/ВидДеятельности = 'ИПКРЫМ' or $pd/ВидДеятельности = 'ДОГКРЫМ')
							then if (not(local:notExistsOrEmpty($c/ФактПроживанияКрым)))
								then ()
								else local:result(local:nodePosition($pd/ВидДеятельности),'','СНИЛС, ФИО',concat($c/СтраховойНомер, ', ', local:getFIO($c/ФИО)))
						else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="20">
<Описание>Если 'ВидДеятельности' равен 'ТДКРЫМ' или 'ИПКРЫМ' или 'ДОГКРЫМ', то дата начала и дата конца периода работы дожны быть больше или равны 01.01.2002 и меньше 01.01.2016</Описание>
<РезультатЗапроса>
{

let $result := for $c in $conv
               return for $pd in $c/СтажДоРегистрации/ПериодДеятельности
                      let $activityKind := $pd/ВидДеятельности
                      where $activityKind = ("ТДКРЫМ", "ИПКРЫМ", "ДОГКРЫМ")
                      return for $p in $pd/ВсеПериодыРаботы/ПериодРаботы
                             let $begDate := $p/ОсновнаяСтрока/ДатаНачалаПериода
                             let $endDate := $p/ОсновнаяСтрока/ДатаКонцаПериода
                             let $begDateNormalized := local:normalize-date($begDate)
                             let $endDateNormalized := local:normalize-date($endDate)
                             let $lowerLimit := xs:date("2002-01-01")
                             let $upperLimit := xs:date("2016-01-01")
                             let $message := string-join(($c/СтраховойНомер, local:getFIO($c/ФИО)), ", ")
                             return if (($begDateNormalized < $lowerLimit) or ($begDateNormalized >= $upperLimit))
                                    then local:result(local:nodePosition($begDate), '', 'СНИЛС, ФИО', $message)
                                    else if (($endDateNormalized < $lowerLimit) or ($endDateNormalized >= $upperLimit))
                                    then local:result(local:nodePosition($endDate), '', 'СНИЛС, ФИО', $message)
                                    else ()
return local:getResult($result)
}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="24">
<Описание>Если 'ВидДеятельности' равен 'ТДДЛ', 'ТДУЗХ', 'ДОГИП', 'ТДДЛ-КОМИС', 'ТДУЗХ-КОМИС', 'ДОГИП-КОМИС' или 'РАБОТА-КОМИС', то дата начала и дата конца периода работы должны быть больше или равны 01.01.2002 и меньше 01.01.2023</Описание>
<РезультатЗапроса>
{

					let $result := for $c in $conv
					return for $pd in $c/СтажДоРегистрации/ПериодДеятельности
                      let $activityKind := $pd/ВидДеятельности
                      where $activityKind = ("ТДДЛ", "ТДУЗХ", "ДОГИП", "ТДДЛ-КОМИС", "ТДУЗХ-КОМИС", "ДОГИП-КОМИС", "РАБОТА-КОМИС")
                      return for $p in $pd/ВсеПериодыРаботы/ПериодРаботы
                             let $begDate := $p/ОсновнаяСтрока/ДатаНачалаПериода
                             let $endDate := $p/ОсновнаяСтрока/ДатаКонцаПериода
                             let $begDateNormalized := local:normalize-date($begDate)
                             let $endDateNormalized := local:normalize-date($endDate)
                             let $lowerLimit := xs:date("2002-01-01")
                             let $upperLimit := xs:date("2023-01-01")
                             let $message := string-join(($c/СтраховойНомер, local:getFIO($c/ФИО)), ", ")
                             return if (($begDateNormalized < $lowerLimit) or ($begDateNormalized >= $upperLimit))
                                    then local:result(local:nodePosition($begDate), '', 'СНИЛС, ФИО', $message)
                                    else if (($endDateNormalized < $lowerLimit) or ($endDateNormalized >= $upperLimit))
                                    then local:result(local:nodePosition($endDate), '', 'СНИЛС, ФИО', $message)
                                    else ()
					return local:getResult($result)
				}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="25">
<Описание>Если 'ВидДеятельности' равен 'ДОГИП', то один из элементов 'ФактПроживанияДНРЛНРЗОХО', 'ФактПроживанияДНРЛНР', 'ФактПроживанияЗОХО' должен быть заполнен</Описание>
<РезультатЗапроса>
{

			local:getResult( 
			for $c in $conv
            return for $pd in $c/СтажДоРегистрации/ПериодДеятельности
              let $activityKind := $pd/ВидДеятельности
				let $message := string-join(($c/СтраховойНомер, local:getFIO($c/ФИО)), ", ")
                      where $activityKind = "ДОГИП" and not(exists($c/ФактПроживанияДНРЛНРЗОХО) or exists($c/ФактПроживанияДНРЛНР) or exists($c/ФактПроживанияЗОХО))
                      return local:result(local:nodePosition($c), '', 'СНИЛС, ФИО', $message)
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="26">
<Описание>Если 'ВидДеятельности' равен 'ТДДЛ', то элемент 'ФактПроживанияДНРЛНР' должен быть заполнен</Описание>
<РезультатЗапроса>
{

			local:getResult( 
			for $c in $conv
            return for $pd in $c/СтажДоРегистрации/ПериодДеятельности
              let $activityKind := $pd/ВидДеятельности
				let $message := string-join(($c/СтраховойНомер, local:getFIO($c/ФИО)), ", ")
                      where $activityKind = "ТДДЛ" and not(exists($c/ФактПроживанияДНРЛНР))
                      return local:result(local:nodePosition($c), '', 'СНИЛС, ФИО', $message)
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="27">
<Описание>Если 'ВидДеятельности' равен 'ТДУЗХ', то элемент 'ФактПроживанияЗОХО' должен быть заполнен</Описание>
<РезультатЗапроса>
{

			local:getResult( 
			for $c in $conv
            return for $pd in $c/СтажДоРегистрации/ПериодДеятельности
              let $activityKind := $pd/ВидДеятельности
				let $message := string-join(($c/СтраховойНомер, local:getFIO($c/ФИО)), ", ")
                      where $activityKind = "ТДУЗХ" and not(exists($c/ФактПроживанияЗОХО))
                      return local:result(local:nodePosition($c), '', 'СНИЛС, ФИО', $message)
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
