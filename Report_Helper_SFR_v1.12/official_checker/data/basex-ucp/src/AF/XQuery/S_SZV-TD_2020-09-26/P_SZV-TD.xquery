declare default element namespace 'http://пф.рф/СЗВ-ТД/2020-09-26';
declare namespace УТ = "http://пф.рф/УТ/2017-08-21";
declare namespace АФ = "http://пф.рф/АФ/2018-12-07";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare variable $info:=$root/СЗВ-ТД;
declare variable $kppArray:=$root//УТ:КПП;
declare variable $snArray:=$root//УТ:СНИЛС;
declare variable $innArray:=$root//УТ:ИНН;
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
<БлокПроверок ID="ЭТК.СЗВ-ТД.1" name="Блок проверок документов по форме 'Сведения о трудовой деятельности зарегистрированного лица'">
<Проверка ID="1">
<Описание>'Дата заполнения сведений' не может быть позже текущей даты и не может быть меньше 2020 года</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $curdt := xs:date(current-dateTime() + xs:dayTimeDuration('PT9H'))
					return if ($info/ДатаЗаполнения <= $curdt and $info/ДатаЗаполнения >= '2020-01-01') then ()
					else local:result(
						local:nodePosition($info/ДатаЗаполнения),
						'',
						'',
						'')
				)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>'Дата мероприятия' не может быть позже текущей даты</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $curdt := current-date()
					for $zl in $info/ЗЛ
					for $td in $zl/ТрудоваяДеятельность
						for $m in ($td/Мероприятие | $td/МероприятиеОтменяемое)							
							let $dt := if (exists($m/Дата)) then $m/Дата else $m/ДатаОтмены
							return if ($dt <= $curdt) then ()
							else local:result(
								local:nodePosition($dt),
								'',
								'СНИЛС, ФИО',
								concat($zl/УТ:СНИЛС, ', ', local:getFIO($zl/УТ:ФИО)))
				)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>'Дата мероприятия' не может быть позже 'Даты заполнения'</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $transferdt := $info/ДатаЗаполнения
					for $zl in $info/ЗЛ					
					for $td in $zl/ТрудоваяДеятельность
						for $m in ($td/Мероприятие | $td/МероприятиеОтменяемое)							
							let $dt := if (exists($m/Дата)) then $m/Дата else $m/ДатаОтмены
							return if ($dt <= $transferdt) then ()
							else local:result(
								local:nodePosition($dt),
								'',
								'СНИЛС, ФИО',
								concat($zl/УТ:СНИЛС, ', ', local:getFIO($zl/УТ:ФИО)))
				)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>Если указан период 'Дата с...Дата по', то 'Дата с' не может быть позже 'Даты по'</Описание>
<РезультатЗапроса>
{
local:getResult(					
					for $zl in $info/ЗЛ
					for $td in $zl/ТрудоваяДеятельность
						for $m in $td/Мероприятие
						where local:existsAndNotEmpty($m/ДатаС) and local:existsAndNotEmpty($m/ДатаПо)
							return if ($m/ДатаС <= $m/ДатаПо) then ()
							else local:result(
								local:nodePosition($m),
								'',
								
								'СНИЛС, ФИО',
								concat($zl/УТ:СНИЛС, ', ', local:getFIO($zl/УТ:ФИО)))
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>Если вид мероприятия принимает значение 'ПРИЕМ', 'ПЕРЕВОД', 'ПРИОСТАНОВЛЕНИЕ', 'ВОЗОБНОВЛЕНИЕ' то должен быть заполнен один из элементов 'Должность' и(или) 'Сведения'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $zl in $info/ЗЛ
					for $td in $zl/ТрудоваяДеятельность
						for $m in $td/Мероприятие
						where $m/Вид = ('1', '2', '7', '8')
						return if (local:existsAndNotEmpty($m/Должность) or local:existsAndNotEmpty($m/Сведения)) then ()
							else local:result(
								local:nodePosition($m),
								'',
								'СНИЛС, ФИО',
								concat($zl/УТ:СНИЛС, ', ', local:getFIO($zl/УТ:ФИО)))
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="7">
<Описание>Если вид мероприятия принимает значение 'ПЕРЕИМЕНОВАНИЕ', то в обязательном порядке должен быть заполнен элемент 'Сведения'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $zl in $info/ЗЛ
					for $td in $zl/ТрудоваяДеятельность
						for $m in $td/Мероприятие
						where $m/Вид = '3'
							return if (local:existsAndNotEmpty($m/Сведения)) then ()
							else local:result(
								local:nodePosition($m),
								'',
								'СНИЛС, ФИО',
								concat($zl/УТ:СНИЛС, ', ', local:getFIO($zl/УТ:ФИО)))
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="12">
<Описание>Если вид мероприятия принимает значение 'УСТАНОВЛЕНИЕ (ПРИСВОЕНИЕ)', то должны быть обязательно заполнены элементы: 'Сведения' и(или) 'Должность'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $zl in $info/ЗЛ
					for $td in $zl/ТрудоваяДеятельность
						for $m in $td/Мероприятие
						where $m/Вид = '4'
							return if (
									local:existsAndNotEmpty($m/Сведения)
								or local:existsAndNotEmpty($m/Должность)	
								) then ()
							else local:result(
								local:nodePosition($m),
								'',
								'СНИЛС, ФИО',
								concat($zl/УТ:СНИЛС, ', ', local:getFIO($zl/УТ:ФИО)))
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="15">
<Описание>Если вид мероприятия принимает значение 'ЗАПРЕТ ЗАНИМАТЬ ДОЛЖНОСТЬ (ВИД ДЕЯТЕЛЬНОСТИ)', то должны быть заполнены элементы: 'Сведения' и(или) 'Должность'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $zl in $info/ЗЛ
					for $td in $zl/ТрудоваяДеятельность
						for $m in $td/Мероприятие
						where $m/Вид = '6'
							return if (
									local:existsAndNotEmpty($m/Сведения)					
								or local:existsAndNotEmpty($m/Должность)					
								) then ()
							else local:result(
								local:nodePosition($m),
								'',
								'СНИЛС, ФИО',
								concat($zl/УТ:СНИЛС, ', ', local:getFIO($zl/УТ:ФИО)))
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="16">
<Описание>Уникальный идентификатор мероприятия (UUID) не должен повторяться в пределах документа</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $uuids := $info/ЗЛ/ТрудоваяДеятельность/Мероприятие/UUID
					let $uuidsNotChecked := $info/ЗЛ/ТрудоваяДеятельность/Мероприятие/UUID
					for $uuid at $pos in $uuids
					let $uuidsNotChecked := remove($uuidsNotChecked,$pos)
					where count(index-of($uuidsNotChecked, $uuid)) > 0
					return local:result(local:nodePosition($uuid),concat('UUID = ', $uuid, ' не уникальный'),'','')
					)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="17">
<Описание>Если вид мероприятия принимает значение 'УВОЛЬНЕНИЕ', то элемент 'Причина' обязательно должен быть указан</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $zl in $info/ЗЛ
					for $td in $zl/ТрудоваяДеятельность
					for $m in $td/Мероприятие
					where $m/Вид = '5'
					return if (local:existsAndNotEmpty($m/Причина)) 
					then ()
					else local:result(
					local:nodePosition($m),
					'',
					'СНИЛС, ФИО',
					concat($zl/УТ:СНИЛС, ', ', local:getFIO($zl/УТ:ФИО)))
					)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="20">
<Описание>Сведения о трудовой деятельности должны содержать хотя бы один из блоков 'Заявления' или 'Трудовая деятельность'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $zl in $info/ЗЛ
					return if (local:existsAndNotEmpty($zl/ТрудоваяДеятельность) or local:existsAndNotEmpty($zl/Заявления)) then ()
					else 
					local:result(
					local:nodePosition($zl),
					'',
					'СНИЛС, ФИО',
					concat($zl/УТ:СНИЛС, ', ', local:getFIO($zl/УТ:ФИО)))
					)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="21">
<Описание>Если статус заявления - 'Подано', то Дата подачи заявления должна быть указана</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $zl in $info/ЗЛ
					for $td in $zl/Заявления
					for $m in ($td/ЗаявлениеОПродолжении | $td/ЗаявлениеОПредоставлении)							
					return if ($m/СтатусЗаявленияОПродолжении | $m/СтатусЗаявленияОПредоставлении = 1) then
					if (local:existsAndNotEmpty($m/Дата)) then ()
					else 
						local:result(
						local:nodePosition($m),
						'',
						'СНИЛС, ФИО',
						concat($zl/УТ:СНИЛС, ', ', local:getFIO($zl/УТ:ФИО)))
					else ()
					)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="23">
<Описание>ФИО руководителя должно быть указано, и в расшифровке подписи должно быть заполнено хотя бы одно из полей: «Фамилия» и (или) «Имя»</Описание>
<РезультатЗапроса>
{
local:getResult(
					if (local:existsAndNotEmpty($info/Руководитель/УТ:ФИО/УТ:Фамилия) or (local:existsAndNotEmpty($info/Руководитель/УТ:ФИО/УТ:Имя))) then ()
					else local:result(
					local:nodePosition($info/Руководитель/УТ:ФИО),
					'',
					'ФИО',
					concat(local:getFIO($info/Руководитель/УТ:ФИО), ''))
					)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="24">
<Описание>Номер документа основания мероприятия (приказа (распоряжения), или иного документа указывается без знака «№»</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $zl in $info/ЗЛ
					for $td in $zl/ТрудоваяДеятельность
					for $m in $td/Мероприятие
					for $os in $m/Основание
					return if (contains($os/Номер, '№')) then local:result(
					local:nodePosition($os/Номер),
					'',
					'СНИЛС, ФИО',
					concat($zl/УТ:СНИЛС, ', ', local:getFIO($zl/УТ:ФИО)))
					else ()
					)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="26">
<Описание>Дата документа-основания не может быть позже Даты заполнения</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $date := $info/ДатаЗаполнения
					for $zl in $info/ЗЛ
					for $td in $zl/ТрудоваяДеятельность
					for $m in $td/Мероприятие
					for $os in $m/Основание
					return if ($os/Дата <= $date) then ()
					else local:result(
					local:nodePosition($os/Дата),
					'',
					'СНИЛС, ФИО',
					concat($zl/УТ:СНИЛС, ', ', local:getFIO($zl/УТ:ФИО)))
					)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="27">
<Описание>Значение элемента ИНН не должно состоять из одних нулей</Описание>
<РезультатЗапроса>
{
local:getResult(if (count($innArray) > 0) then
					for $item in $innArray
					return if (translate($item,'0','') = '') then local:result(local:nodePosition($item),'','','') else ()
					else ())}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="28">
<Описание>Если значение элемента ИНН десятитизначное число, то значение элемента КПП должно быть ненулевым. Если значение элемента ИНН двенадцатизначное число, то элемент КПП должен отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult( 
					if (string-length($info/Работодатель/УТ:ИНН) = 10)
							then if (translate($info/Работодатель/УТ:КПП,'0','') = '')
							then local:result(local:nodePosition($info/Работодатель/УТ:ИНН),'','','')
									else ()
							else if (string-length($info/Работодатель/УТ:ИНН) = 12)
									then if (local:notExistsOrEmpty($info/Работодатель/УТ:КПП))
											then ()
											else local:result(local:nodePosition($info/Работодатель/УТ:ИНН),'','','')
									else ()
					)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="29">
<Описание>Значение элемента СНИЛС не должно состоять из одних нулей</Описание>
<РезультатЗапроса>
{
local:getResult(if (count($snArray) > 0) then
					for $item in $snArray
					return if (translate($item,'0','') = '-- ') then 
					local:result(
					local:nodePosition($item),
					'',
					'СНИЛС, ФИО',
					concat($item, ', ', local:getFIO($item/parent::ЗЛ/УТ:ФИО)))
					else ()
					else ())}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="30">
<Описание>Контрольные цифры ИНН организации, индивидуального предпринимателя должны быть числом, подсчитанным по Алгоритму формирования контрольного числа ИНН</Описание>
<РезультатЗапроса>
{
local:getResult(if (count($innArray) > 0) then
					for $inn in $innArray
					return if (string-length($inn) = 12 and substring($inn,11) != '--') then
					let $n1 := xs:integer(substring($inn,11,1))
					let $n2 := xs:integer(substring($inn,12,1))
					let $koef1 := (7,2,4,10,3,5,9,4,6,8)
					let $koef2 := (3,7,2,4,10,3,5,9,4,6,8)
					let $inn10 := local:chars(substring($inn,1,10))
					let $inn11 := local:chars(substring($inn,1,11))
					let $tmps1 := sum(
					for $i in 1 to 10
					return $koef1[$i] * xs:integer($inn10[$i])
					) mod 11
					let $tmps2 := sum(
					for $i in 1 to 11
					return $koef2[$i] * xs:integer($inn11[$i])
					) mod 11
					let $s1 := if ($tmps1 > 9) then $tmps1 mod 10 else $tmps1
					let $s2 := if ($tmps2 > 9) then $tmps2 mod 10 else $tmps2
					return if ($s1 = $n1 and $s2 = $n2) then () else local:result(local:nodePosition($inn),'','','')
					else
					let $n := xs:integer(substring($inn,10,1))
					let $koef := (2,4,10,3,5,9,4,6,8)
					let $inn9 := local:chars(substring($inn,1,9))
					let $tmps := sum(
					for $i in 1 to 9
					return $koef[$i] * xs:integer($inn9[$i])
					) mod 11
					let $s := if ($tmps > 9) then $tmps mod 10 else $tmps
					return if ($s = $n) then () else local:result(local:nodePosition($inn),'','','')
					else ())}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="31">
<Описание>Дата подачи заявления не может быть позже текущей даты и не может быть меньше 2020 года</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $curdt := current-date()
					for $zl in $info/ЗЛ
					for $td in $zl/Заявления
					for $m in ($td/ЗаявлениеОПродолжении | $td/ЗаявлениеОПредоставлении)
					return if (local:existsAndNotEmpty($m/Дата)) then 
						if ($m/Дата <= $curdt and $m/Дата >= '2020-01-01') then ()
					else local:result(
					local:nodePosition($m/Дата),
					'',
					'СНИЛС, ФИО',
					concat($zl/УТ:СНИЛС, ', ', local:getFIO($zl/УТ:ФИО)))
					else ())
				}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="33">
<Описание>Дата документа-основания не может быть меньше Даты рождения</Описание>
<РезультатЗапроса>
{

					local:getResult(
						if (count($info/ЗЛ[ТрудоваяДеятельность]) > 0) then
							for $zl in $info/ЗЛ[ТрудоваяДеятельность]
								return if (not(local:notExistsOrEmpty($zl/ДатаРожденияОсобая)) and
									not(local:notExistsOrEmpty($zl/ДатаРожденияОсобая/УТ:День)) and $zl/ДатаРожденияОсобая/УТ:День != 0 and
									(local:notExistsOrEmpty($zl/ДатаРожденияОсобая/УТ:Месяц) or $zl/ДатаРожденияОсобая/УТ:Месяц = 0)
									) then
									local:result(local:nodePosition($zl/ДатаРожденияОсобая), '', 'Дата рождения особая', 'Неверная структура блока')
								else
									let $date := if (not(local:notExistsOrEmpty($zl/ДатаРождения))) then $zl/ДатаРождения else local:getDateFromSpecial($zl/ДатаРожденияОсобая)
									return if (count($zl/ТрудоваяДеятельность/Мероприятие) > 0) then
										for $m in $zl/ТрудоваяДеятельность/Мероприятие
											for $os in $m/Основание
												return if ($os/Дата >= $date) then ()
												else local:result(
													local:nodePosition($os/Дата),
													'',
													'СНИЛС, ФИО',
													concat($zl/УТ:СНИЛС, ', ', local:getFIO($zl/УТ:ФИО))
												)
									else ()
						else ()
					)
				}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="34">
<Описание>Дата отмены мероприятия не может быть позже ‘Даты заполнения’ и не может быть меньше 2020 года</Описание>
<РезультатЗапроса>
{

					local:getResult(
						if (count($info/ЗЛ[ТрудоваяДеятельность]) > 0) then
							let $fillDate := $info/ДатаЗаполнения
							for $zl in $info/ЗЛ[ТрудоваяДеятельность]
								return if (count($zl/ТрудоваяДеятельность/МероприятиеОтменяемое) > 0) then
									for $m in $zl/ТрудоваяДеятельность/МероприятиеОтменяемое
										let $cancelDate := $m/ДатаОтмены
										let $canceledDate := xs:date('2020-01-01')
										return if ($cancelDate <= $fillDate and $cancelDate >= $canceledDate) then ()
										else local:result(
											local:nodePosition($cancelDate),
											'',
											'СНИЛС, ФИО',
											concat($zl/УТ:СНИЛС, ', ', local:getFIO($zl/УТ:ФИО))
										)
								else ()
						else ()
					)
				}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="36">
<Описание>Если вид мероприятия принимает значение 'ПРИОСТАНОВЛЕНИЕ' или 'ВОЗОБНОВЛЕНИЕ', то значение элемента 'Дата' блока 'Мероприятие' не может быть раньше 21 сентября 2022 года
			</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $zl in $info/ЗЛ
					for $td in $zl/ТрудоваяДеятельность
						for $m in $td/Мероприятие
						where $m/Вид = ('7', '8')
						return if (xs:date($m/Дата) > xs:date('2022-09-20')) then ()
							else local:result(
								local:nodePosition($m),
								'',
								'СНИЛС, ФИО',
								concat($zl/УТ:СНИЛС, ', ', local:getFIO($zl/УТ:ФИО)))
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="37">
<Описание>Дата документа-основания не может быть позже 31.12.2022</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $date := xs:date('2022-12-31')
					for $zl in $info/ЗЛ
					for $td in $zl/ТрудоваяДеятельность
					for $m in $td/Мероприятие
					for $os in $m/Основание
					return if ($os/Дата <= $date) then ()
					else local:result(
					local:nodePosition($os/Дата),
					'',
					'СНИЛС, ФИО',
					concat($zl/УТ:СНИЛС, ', ', local:getFIO($zl/УТ:ФИО)))
					)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>

