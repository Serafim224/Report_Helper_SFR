declare default element namespace 'http://пф.рф/СЗВ-ТД/2020-09-26';
declare namespace УТ = "http://пф.рф/УТ/2017-08-21";
declare namespace АФ = "http://пф.рф/АФ/2018-12-07";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare variable $info:=$root/СЗВ-ТД;
declare variable $spaceCheck:=($root//Сведения, $root//Должность, $root//Наименование, $root//Номер, $root//Серия, $root//Причина, $root//УТ:НормативныйДокумент, $root//УТ:Статья, $root//УТ:Часть, $root//УТ:Пункт, $root//УТ:Подпункт,  $root//Статья, $root//Часть, $root//Пункт, $root//Подпункт, $root//Абзац);
declare function local:nodeIndex($nodes as node()*, $nodeToFind as node()) as xs:integer
{

				for $seq in (1 to count($nodes))
				return $seq[$nodes[$seq] is $nodeToFind]
			
};
declare function local:nodePosition($node as node()?) as node()
{

				element {xs:QName("Результат")}
				{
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
declare function local:dynamic-path($parent as node(), $path as xs:string) as item()*
{

				let $nextStep := local:substring-before-if-contains($path, '/')
				let $restOfSteps := substring-after($path, '/')
				for $child in ($parent/*[local:name-test(name(), $nextStep)], $parent/@*[local:name-test(name(), substring-after($nextStep, '@'))])
				return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
				else $child
			
};
declare function local:get-path($parent as node(), $path as xs:string) as item()*
{

				let $resultPath := local:dynamic-path($parent, $path)
				return if (normalize-space(string($resultPath)) = '') then local:get-path($parent/parent::*, $path)
				else $resultPath
			
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
declare function local:chars($arg as xs:string?) as xs:string*
{
for $ch in string-to-codepoints($arg)
				return codepoints-to-string($ch)
};
declare function local:repeat-string($stringToRepeat as xs:string?, $count as xs:integer) as xs:string
{
string-join((for $i in 1 to $count return $stringToRepeat),'')
};
declare function local:pad-integer-to-length($integerToPad as xs:anyAtomicType?, $length as xs:integer) as xs:string
{

				concat(
					local:repeat-string(
						'0',$length - string-length(string($integerToPad))
					), string($integerToPad)
				)
			
};
declare function local:isLeapYear($year as xs:integer) as xs:boolean
{

				($year mod 4 = 0 and $year mod 100 != 0) or $year mod 400 = 0
			
};
declare function local:daysInMonth($month as xs:integer, $year as xs:integer) as xs:integer
{

				if ($month = 2 and local:isLeapYear($year)) then 29
				else (31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31)[$month]
			
};
declare function local:getDateFromSpecial($specialDate) as xs:date
{

let $year := $specialDate/УТ:Год
let $month := $specialDate/УТ:Месяц
let $month :=
  if (local:notExistsOrEmpty($month) or $month = ('0', '00')) then
    7
  else
    if ($month > 12) then
      12
    else
      $month
let $daysInMonth := local:daysInMonth($month, $year)
let $day := $specialDate/УТ:День
let $day :=
  if (local:notExistsOrEmpty($day) or $day = ('0', '00')) then
    1
  else
    if ($day > $daysInMonth) then
      $daysInMonth
    else
      $day
return
  xs:date(string-join(($year, local:pad-integer-to-length($month, 2), local:pad-integer-to-length($day, 2)), '-'))

};
<БлокПроверок ID="ЭТК.СЗВ-ТД_2020-09-26.1" name="Блок проверок формата документа 'Сведения о трудовой деятельности зарегистрированного лица' от 2020-09-26">
<Проверка ID="1">
<Описание>Если вид мероприятия принимает значение 'УВОЛЬНЕНИЕ', то должны быть обязательно заполнен блок 'Основание увольнения'</Описание>
<РезультатЗапроса>
{

					local:getResult(
						for $zl in $info/ЗЛ
							return if (count($zl/ТрудоваяДеятельность/Мероприятие[Вид = 5]) > 0) then
								for $m in $zl/ТрудоваяДеятельность/Мероприятие[Вид = 5]
									return if (count($m/ОснованиеУвольнения/child::*) > 0) then ()
										else local:result(local:nodePosition($m), '', 'СНИЛС, ФИО',	concat($zl/УТ:СНИЛС, ', ', local:getFIO($zl/УТ:ФИО)))
							else ()
					)
				}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Значения элементов (в случае их указания) "Наименование документа-основания", "Номер документа-основания", "Серия документа-основания", "Должность", "Иные сведения о мероприятии",
				"Причина увольнения", "Основание увольнения – Нормативный документ”, "Основание увольнения - Статья", "Основание увольнения – Часть статьи", "Основание увольнения - Пункт",
				"Основание увольнения - Подпункт" "Основание увольнения - Абзац" не должны состоять из одних пробелов</Описание>
<РезультатЗапроса>
{

					local:getResult(
						for $m in $spaceCheck
							return if (exists($m) and local:isEmpty($m)) then
								let $fio := $m/ancestor::*[local-name(.) = 'ЗЛ']/УТ:ФИО
								let $snils := $m/ancestor::*[local-name(.) = 'ЗЛ']/УТ:СНИЛС
								return local:result(local:nodePosition($m),	'',	'СНИЛС, ФИО', concat($snils, ', ', local:getFIO($fio)))
							else()
					)
				}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>Если вид мероприятия принимает значение «ПРИЕМ», «ПЕРЕВОД», «УВОЛЬНЕНИЕ», «ПРИОСТАНОВЛЕНИЕ» или «ВОЗОБНОВЛЕНИЕ» и «Дата проведения мероприятия» больше или равна 1 июля 2021, то должен быть обязательно заполнен «Код выполняемой функции по ОКЗ»</Описание>
<РезультатЗапроса>
{

					local:getResult(
						for $zl in $info/ЗЛ
							return if (count($zl/ТрудоваяДеятельность/Мероприятие[Вид = (1, 2, 5, 7, 8)]) > 0) then
								for $m in $zl/ТрудоваяДеятельность/Мероприятие[Вид = (1, 2, 5, 7, 8)]
									return if ($m/Дата >= xs:date('2021-07-01')) then
											if (not(local:notExistsOrEmpty($m/КодВФпоОКЗ))) then ()
											else local:result(local:nodePosition($m), '', 'СНИЛС, ФИО',	concat($zl/УТ:СНИЛС, ', ', local:getFIO($zl/УТ:ФИО)))
										else ()
							else ()
					)
				}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>Если Тип основания выбран «ИНОЕ», то «Нормативный документ» должен быть указан и не должен содержать значение «Трудовой кодекс Российской Федерации»</Описание>
<РезультатЗапроса>
{

					local:getResult(
						for $zl in $info/ЗЛ
							return if (count($zl/ТрудоваяДеятельность/Мероприятие) > 0) then
								for $m in $zl/ТрудоваяДеятельность/Мероприятие
									return if (count($m/ОснованиеУвольнения/child::*) > 0) then
										if ($m/ОснованиеУвольнения/ТипОснованияУвольнения = 'ИНОЕ') then
											if (not(local:notExistsOrEmpty($m/ОснованиеУвольнения/НормативныйДокумент)) and
												not(lower-case($m/ОснованиеУвольнения/НормативныйДокумент) = ('трудовой кодекс российской федерации'))) then ()
											else local:result(local:nodePosition($m/ОснованиеУвольнения), '', 'СНИЛС, ФИО',	concat($zl/УТ:СНИЛС, ', ', local:getFIO($zl/УТ:ФИО)))
										else ()
									else ()
							else ()
					)
				}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="7">
<Описание>Если Тип основания выбран «ТК РФ», то «Нормативный документ» должен содержать значение «Трудовой кодекс Российской Федерации»</Описание>
<РезультатЗапроса>
{

					local:getResult(
						for $zl in $info/ЗЛ
							return if (count($zl/ТрудоваяДеятельность/Мероприятие) > 0) then
								for $m in $zl/ТрудоваяДеятельность/Мероприятие
									return if (count($m/ОснованиеУвольнения/child::*) > 0) then
										if ($m/ОснованиеУвольнения/ТипОснованияУвольнения = 'ТК РФ') then
										if (not(local:notExistsOrEmpty($m/ОснованиеУвольнения/НормативныйДокумент)) and
										(lower-case($m/ОснованиеУвольнения/НормативныйДокумент) = ('трудовой кодекс российской федерации'))) then ()
										else local:result(local:nodePosition($m/ОснованиеУвольнения), '', 'СНИЛС, ФИО',	concat($zl/УТ:СНИЛС, ', ', local:getFIO($zl/УТ:ФИО)))
										else ()
									else ()
							else ()
					)
				}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="8">
<Описание>«Дата мероприятия» не может быть меньше «Даты рождения»</Описание>
<РезультатЗапроса>
{

					local:getResult(
						for $zl in $info/ЗЛ
							let $dateBirth := if ($zl[ДатаРождения]) then $zl/ДатаРождения else local:getDateFromSpecial($zl/ДатаРожденияОсобая)
							return if (count($zl/ТрудоваяДеятельность/Мероприятие) > 0) then
								for $m in $zl/ТрудоваяДеятельность/Мероприятие
									return if ($m/Дата >= $dateBirth) then ()
									else local:result(local:nodePosition($m/Дата), '', 'СНИЛС, ФИО', concat($zl/УТ:СНИЛС, ', ', local:getFIO($zl/УТ:ФИО)))
							else ()
					)
				}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="9">
<Описание>Указание для исходного мероприятия одновременно параметров "Код выполняемой функции по ОКЗ" и "Код выполняемой функции" недопустимо</Описание>
<РезультатЗапроса>
{

let $result := for $registeredPerson in $info/ЗЛ
               let $insuranceNumber := $registeredPerson/УТ:СНИЛС
               let $fullName := local:getFIO($registeredPerson/УТ:ФИО)
               let $message := string-join(($insuranceNumber, $fullName), ", ")
               return for $event in $registeredPerson/ТрудоваяДеятельность/Мероприятие
                      let $eventCode1 := $event/КодВФ
                      let $eventCode2 := $event/КодВФпоОКЗ
                      where exists($eventCode1)
                            and exists($eventCode2)
                            return local:result(local:nodePosition($event), "", "СНИЛС, ФИО", $message)
return if ($result)
       then $result
       else local:result("0", "", "", "")
}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>

