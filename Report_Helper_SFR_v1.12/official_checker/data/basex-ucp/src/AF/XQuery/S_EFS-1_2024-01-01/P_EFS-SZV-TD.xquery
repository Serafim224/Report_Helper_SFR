declare default element namespace 'http://пф.рф/ЕФС-1/2024-01-01';
declare namespace УТ = "http://пф.рф/УТ/2017-08-21";
declare namespace ЕФС = "http://пф.рф/ВС/ЕФС/2024-01-01";
declare namespace ВС = "http://пф.рф/ВС/типы/2017-10-23";
declare namespace АФ = "http://пф.рф/АФ/2018-12-07";
declare namespace КВАФ = "http://пф.рф/АФ";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare variable $info:=$root/ЕФС-1;
declare variable $event:=$info/СЗВ/ЗЛ/СЗВ-ТД/ТД/Мероприятие;
declare function local:getResult($r as item()*) as item()*
{
if ($r) then $r else <Результат>0</Результат>
};
declare function local:result($node as node()?, $expected as xs:anyAtomicType, $name as xs:string, $value as xs:anyAtomicType) as node()
{
<Результат><ПутьДоЭлемента>{local:nodePosition($node)}</ПутьДоЭлемента><ОжидаемоеЗначение>{$expected}</ОжидаемоеЗначение><Объект><Наименование>{$name}</Наименование><Значение>{$value}</Значение></Объект></Результат>
};
declare function local:nodePosition($node as node()?) as xs:string?
{
let $prefixes := () let $prefixes := for $s in in-scope-prefixes($root) return insert-before($prefixes, 1, $s) let $ns := () let $ns := for $p in $prefixes return insert-before($ns, 1, concat('Q{', namespace-uri-for-prefix($p, $root), '}')) return local:replacePathWithPrefixes(path($node), $ns, $prefixes)
};
declare function local:replacePathWithPrefixes($path as xs:string?, $namespaces as xs:string*, $prefixes as xs:string*) as xs:string?
{
if (count($namespaces) > 0) then local:replacePathWithPrefixes(replace($path, replace($namespaces[1], '(\.|\[|\]|\\|\||\-|\^|\$|\?|\*|\+|\{|\}|\(|\))', '\\$1'), if (normalize-space($prefixes[1]) = '') then '' else concat($prefixes[1], ':')), $namespaces[position() > 1], $prefixes[position() > 1]) else $path
};
declare function local:isEmpty($e) as xs:boolean
{
empty($e) or normalize-space($e) = ''
};
declare function local:info($p as element()) as xs:string
{
string-join(($p/УТ:СНИЛС, normalize-space(string-join(($p/УТ:ФИО/УТ:Фамилия, $p/УТ:ФИО/УТ:Имя, $p/УТ:ФИО/УТ:Отчество), ' '))), ', ')
};
declare function local:getFIO($fio) as xs:string
{

				concat($fio/УТ:Фамилия, ' ', $fio/УТ:Имя, if (local:isEmpty($fio/УТ:Отчество)) then '' else concat(' ', $fio/УТ:Отчество))
			
};
<БлокПроверок ID="ВС.ЕФС-СЗВ-ТД.1" name="Блок проверок информации подраздела 1.1 ЕФС-1">
<Проверка ID="1">
<Описание>Если вид мероприятия принимает значение 'НАЧАЛО ДОГОВОРА ГПХ' элементы 'Сведения', 'Должность', 'ВидПР', 'СтруктурноеПодразделение', 'ЯвляетсяСовместителем', 'ДатаС' и 'ДатаПо'  должны отсутствовать</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $ev in $event
  let $zl := $ev/ancestor::ЗЛ
  let $snils := $zl/УТ:СНИЛС
  let $fio := $zl/УТ:ФИО
  where
    $ev/ЕФС:Вид = '9'
    and
      not(local:isEmpty($ev/ЕФС:Должность)
      and local:isEmpty($ev/ЕФС:ВидПР)
      and local:isEmpty($ev/ЕФС:СтруктурноеПодразделение)
      and local:isEmpty($ev/ЕФС:Сведения)
      and local:isEmpty($ev/ЕФС:ЯвляетсяСовместителем)
      and local:isEmpty($ev/ЕФС:ДатаС)
      and local:isEmpty($ev/ЕФС:ДатаПо))
  return
    local:result($ev, '',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
				)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Если вид мероприятия принимает значения 'НАЧАЛО ДОГОВОРА ГПХ' или 'КОНЕЦ ДОГОВОРА ГПХ', то элемент 'КодВФ' должен принимать одно из значений 'ДГПХ', 'ДАВТ', 'ДОИП', 'ИЗЛД', 'ЛДПИ', 'ДГПХФЛНС' или 'ДАВТФЛНС'</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $ev in $event
  let $zl := $ev/ancestor::ЗЛ
  let $snils := $zl/УТ:СНИЛС
  let $fio := $zl/УТ:ФИО
  where
    $ev/ЕФС:Вид = ('9', '10')
    and
      not($ev/ЕФС:КодВФ = ('ДГПХ', 'ДАВТ', 'ДОИП', 'ИЗЛД', 'ЛДПИ', 'ДГПХФЛНС', 'ДАВТФЛНС'))
  return
    local:result($ev, '',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
				)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>Если вид мероприятия принимает значение 'ПРИЕМ', 'ПЕРЕВОД', 'УСТАНОВЛЕНИЕ (ПРИСВОЕНИЕ)', 'УВОЛЬНЕНИЕ', 'НАЧАЛО ДОГОВОРА ГПХ', 'ОКОНЧАНИЕ ДОГОВОРА ГПХ', 'ПРИОСТАНОВЛЕНИЕ' или 'ВОЗОБНОВЛЕНИЕ' и ‘Дата проведения мероприятия’ больше или равна 1 июля 2021 г., то должен быть обязательно заполнен ‘КодВФпоОКЗ’</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $ev in $event
  let $zl := $ev/ancestor::ЗЛ
  let $snils := $zl/УТ:СНИЛС
  let $fio := $zl/УТ:ФИО
  where
    $ev/ЕФС:Вид = ('1', '2', '4', '5', '7', '8', '9', '10')
    and
      local:isEmpty($ev/ЕФС:КодВФпоОКЗ)
      	and $ev/ЕФС:Дата >= xs:date('2021-07-01')
  return
    local:result($ev, '',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
				)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>Если вид мероприятия принимает значение 'КОНЕЦ ДОГОВОРА ГПХ', то блок 'ОснованиеУвольнения' должен отсутствовать</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $ev in $event
  let $zl := $ev/ancestor::ЗЛ
  let $snils := $zl/УТ:СНИЛС
  let $fio := $zl/УТ:ФИО
  where
    $ev/ЕФС:Вид = '10'
    and
      not(local:isEmpty($ev/ЕФС:ОснованиеУвольнения))
  return
    local:result($ev, '',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
				)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>Если вид мероприятия принимает значение 'ПРИЕМ', 'ПЕРЕВОД', 'УСТАНОВЛЕНИЕ (ПРИСВОЕНИЕ)', 'ПРИОСТАНОВЛЕНИЕ' или 'ВОЗОБНОВЛЕНИЕ' то должен быть заполнен один из элементов 'Должность' и(или) 'Сведения'</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $ev in $event
  let $zl := $ev/ancestor::ЗЛ
  let $snils := $zl/УТ:СНИЛС
  let $fio := $zl/УТ:ФИО
  where
    $ev/ЕФС:Вид = ('1', '2', '4', '7', '8')
    and
      local:isEmpty($ev/ЕФС:Сведения)
      and local:isEmpty($ev/ЕФС:Должность)
  return
    local:result($ev, '',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
				)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>Если 'КодПричиныУвольнения' принимает значение 'иное', то обязательно должны быть заполнены элементы 'Нормативный документ' и хотя бы один из элементов: 'Статья', 'Часть', 'Пункт', 'Подпункт'</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $ev in $event
  let $zl := $ev/ancestor::ЗЛ
  let $snils := $zl/УТ:СНИЛС
  let $fio := $zl/УТ:ФИО
  let $g := $ev/ЕФС:ОснованиеУвольнения
  where
    $g/ЕФС:КодПричиныУвольнения = 'иное'
    and
      local:isEmpty($g/ЕФС:НормативныйДокумент)
      and (local:isEmpty($g/ЕФС:Статья)
      or local:isEmpty($g/ЕФС:Часть)
      or local:isEmpty($g/ЕФС:Пункт)
      or local:isEmpty($g/ЕФС:Подпункт))
  return
    local:result($ev, '',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
				)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="7">
<Описание>'Дата мероприятия' не может быть позже текущей даты</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $ev in $event
  let $zl := $ev/ancestor::ЗЛ
  let $snils := $zl/УТ:СНИЛС
  let $fio := $zl/УТ:ФИО
  where
    xs:date($ev/ЕФС:Дата) > adjust-date-to-timezone(current-date(), ())
  return
    local:result($ev, '',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
				)
)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="8">
<Описание>'Дата мероприятия' не может быть позже 'Даты заполнения'</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $ee in $info
  return
    for $ev in $event
	let $zl := $ev/ancestor::ЗЛ
	let $snils := $zl/УТ:СНИЛС
	let $fio := $zl/УТ:ФИО
    where
      xs:date($ev/ЕФС:Дата) > xs:date($ee/ДатаЗаполнения)
    return
      local:result($ev, '',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
				)
)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="9">
<Описание>Если вид мероприятия принимает значение 'ПЕРЕИМЕНОВАНИЕ', то в обязательном порядке должен быть заполнен элемент 'Сведения'</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $ev in $event
  let $zl := $ev/ancestor::ЗЛ
  let $snils := $zl/УТ:СНИЛС
  let $fio := $zl/УТ:ФИО
  where
    $ev/ЕФС:Вид = '3'
    and
      local:isEmpty($ev/ЕФС:Сведения)
  return
    local:result($ev, '',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
				)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="10">
<Описание>Уникальный идентификатор мероприятия (UUID) не должен повторяться в пределах документа</Описание>
<РезультатЗапроса>
{

local:getResult(
	let $uuids := $info//ЗЛ//Мероприятие/ЕФС:UUID
	let $unique-uuids := distinct-values($uuids)
	for $uuid in $uuids
	let $snils := $uuid/ancestor::ЗЛ/УТ:СНИЛС
	let $fio := $uuid/ancestor::ЗЛ/УТ:ФИО
	let $duplicates := $uuids[. = $uuid]
	where count($duplicates) > 1
	return local:result($uuid, concat('UUID = ', $uuid, ' не уникальный'),'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio)))
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="11">
<Описание>Если вид мероприятия принимает значение 'УВОЛЬНЕНИЕ', то должен быть обязательно заполнен 'КодПричиныУвольнения' в соответствии с Классификатором</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $ev in $event
  let $zl := $ev/ancestor::ЗЛ
  let $snils := $zl/УТ:СНИЛС
  let $fio := $zl/УТ:ФИО
  where
    $ev/ЕФС:Вид = '5'
    and
      local:isEmpty($ev/ЕФС:ОснованиеУвольнения/ЕФС:КодПричиныУвольнения)
  return
    local:result($ev, '',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
				)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="12">
<Описание>Сведения о трудовой деятельности должны содержать хотя бы один из блоков 'Заявления' или 'Трудовая деятельность'</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $ee in $info/СЗВ/ЗЛ
  let $snils := $ee/УТ:СНИЛС
  let $fio := $ee/УТ:ФИО
  where
    exists ($ee/СЗВ-ТД)
    and
    local:isEmpty($ee/СЗВ-ТД/Заявления)
    and
      local:isEmpty($ee/СЗВ-ТД/ТД)
  return
    local:result($ee, '',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
				)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="13">
<Описание>Дата документа-основания не может быть позже Даты заполнения</Описание>
<РезультатЗапроса>
{

(: require "$info" :)
local:getResult(
for $i in $info
  return
    for $b in $i//ЗЛ//Мероприятие/ЕФС:Основание
	let $snils := $b/ancestor::ЗЛ/УТ:СНИЛС
	let $fio := $b/ancestor::ЗЛ/УТ:ФИО
    where
      xs:date($b/ЕФС:Дата) > xs:date($i/ДатаЗаполнения)
    return
      local:result($b, '',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
				)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="14">
<Описание>Значение элемента ИНН не должно состоять из одних нулей</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $e in $info/(Страхователь | СтраховательЗаКоторого)
  let $inn := $e/УТ:ИНН
  where
   	$inn and translate(string($inn), '0', '') = ''
  return
    local:result($inn, '', 'ИНН', $inn)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="15">
<Описание>Значение элемента СНИЛС не должно состоять из одних нулей</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $zl in $info/СЗВ/ЗЛ
  let $snils := $zl/УТ:СНИЛС
  let $fio := $zl/УТ:ФИО
  where
    translate($snils, '0- ', '') = ''
  return
    local:result($snils, '',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
				)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="17">
<Описание>Значения элементов (в случае их указания) ‘Наименование’, ‘Номер’, ‘Серия’, ‘Должность’, ‘Причина увольнения’, ‘Нормативный документ’, ‘Статья’, ‘Часть’, ‘Пункт’, ‘Подпункт’ ‘Абзац’ не должны состоять из одних пробелов</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $ev in $event
  let $s :=
    ($ev/ЕФС:Основание/ЕФС:Наименование,
    $ev/ЕФС:Основание/ЕФС:Номер,
    $ev/ЕФС:Основание/ЕФС:Серия,
    $ev/ЕФС:Сведения,
    $ev/ЕФС:Должность,
    $ev/ЕФС:Причина,
    $ev/ЕФС:ОснованиеУвольнения/ЕФС:НормативныйДокумент,
    $ev/ЕФС:ОснованиеУвольнения/ЕФС:Статья,
    $ev/ЕФС:ОснованиеУвольнения/ЕФС:Часть,
    $ev/ЕФС:ОснованиеУвольнения/ЕФС:Пункт,
    $ev/ЕФС:ОснованиеУвольнения/ЕФС:Подпункт,
    $ev/ЕФС:ОснованиеУвольнения/ЕФС:Абзац)
  return
    for $e in $s
    let $snils := $e/ancestor::ЗЛ/УТ:СНИЛС
  	let $fio := $e/ancestor::ЗЛ/УТ:ФИО
    where
      normalize-space($e) = ''
    return
      local:result($e, '',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
				)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="19">
<Описание>Если вид мероприятия принимает значение 'ПРИОСТАНОВЛЕНИЕ' или 'ВОЗОБНОВЛЕНИЕ', то значение элемента 'Дата' блока 'Мероприятие' не может быть раньше 21 сентября 2022 года</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $ev in $event
  let $zl := $ev/ancestor::ЗЛ
  let $snils := $zl/УТ:СНИЛС
  let $fio := $zl/УТ:ФИО
  where
    $ev/ЕФС:Вид = ('7', '8')
    and
      xs:date($ev/ЕФС:Дата) <= xs:date('2022-09-20')
  return
    local:result($ev, '',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
				)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="20">
<Описание>Если вид мероприятия принимает значение 'УВОЛЬНЕНИЕ', то должен быть обязательно заполнен элемент 'Причина'</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $ev in $event
  let $zl := $ev/ancestor::ЗЛ
  let $snils := $zl/УТ:СНИЛС
  let $fio := $zl/УТ:ФИО
  where
    $ev/ЕФС:Вид = '5'
    and
      local:isEmpty($ev/ЕФС:Причина)
  return
    local:result($ev, '',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
				)
)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="21">
<Описание>«Дата мероприятия» не может быть меньше «Даты рождения»</Описание>
<РезультатЗапроса>
{

local:getResult(
for $e in $info/СЗВ/ЗЛ
  return
    for $ev in $e/СЗВ-ТД/ТД/Мероприятие
	let $zl := $ev/ancestor::ЗЛ
	let $snils := $zl/УТ:СНИЛС
	let $fio := $zl/УТ:ФИО
    let $evdate := $ev/ЕФС:Дата
    let $seq1 :=
    for $i in $ev
    where
    exists($e/УТ:ДатаРождения) and (xs:date($e/УТ:ДатаРождения) > xs:date($evdate))
    return $i
     let $case1 :=
     count($seq1) > 0
    let $seq2 :=
    for $i in $ev
    where
    exists($e/УТ:ДатаРожденияОсобая) and (xs:string($e/УТ:ДатаРожденияОсобая/УТ:Год) > xs:string(substring($evdate, 0, 4)))
    return $i
     let $case2 :=
     count($seq2) > 0
     where $case2 or $case1
    return
      local:result($ev, '',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
				)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="22">
<Описание>Дата документа-основания не может быть меньше «Даты рождения»</Описание>
<РезультатЗапроса>
{

local:getResult(
for $e in $info/СЗВ/ЗЛ
  return
    for $ev in $e/СЗВ-ТД/ТД/Мероприятие
	let $zl := $ev/ancestor::ЗЛ
	let $snils := $zl/УТ:СНИЛС
	let $fio := $zl/УТ:ФИО
    return
    for $doc in $ev/ЕФС:Основание
    let $docdate := $doc/ЕФС:Дата
    let $seq1 :=
    for $i in $doc
    where
    exists($e/УТ:ДатаРождения) and (xs:date($e/УТ:ДатаРождения) > xs:date($docdate))
    return $i
     let $case1 :=
     count($seq1) > 0
    let $seq2 :=
    for $i in $ev
    where
    exists($e/УТ:ДатаРожденияОсобая) and (xs:string($e/УТ:ДатаРожденияОсобая/УТ:Год) > xs:string(substring($docdate, 0, 4)))
    return $i
     let $case2 :=
     count($seq2) > 0
     where $case2 or $case1
    return
      local:result($ev, '',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
				)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="23">
<Описание>Если статус заявления - «Подано», то Дата подачи заявления должна быть указана</Описание>
<РезультатЗапроса>
{

local:getResult(
for $e in $info//СЗВ-ТД/Заявления/*[starts-with(local-name(), 'Заявление')]
let $snils := $e/ancestor::ЗЛ/УТ:СНИЛС
let $fio := $e/ancestor::ЗЛ/УТ:ФИО
let $date := $e/Дата
let $status := $e/СтатусЗаявления
where exists($status) and number($status) = 1 and not(exists($date))
return
  local:result($e, '',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
				)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="24">
<Описание>Если вид мероприятия принимает значение, отличное от 'НАЧАЛО ДОГОВОРА ГПХ', 'ПЕРЕИМЕНОВАНИЕ' или 'КОНЕЦ ДОГОВОРА ГПХ', то элемент 'КодВФ' не должен принимать значений 'ДГПХ', 'ДАВТ', 'ДОИП', 'ИЗЛД', 'ЛДПИ', 'ДГПХФЛНС' или 'ДАВТФЛНС'</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $ev in $event
  let $zl := $ev/ancestor::ЗЛ
  let $snils := $zl/УТ:СНИЛС
  let $fio := $zl/УТ:ФИО
  let $type := $ev/ЕФС:Вид
  let $code := $ev/ЕФС:КодВФ
  where
    exists($type) 
    and not($type = ('3', '9', '10'))
    and exists($code)
    and $code = ('ДГПХ', 'ДАВТ', 'ДОИП', 'ИЗЛД', 'ЛДПИ', 'ДГПХФЛНС', 'ДАВТФЛНС')
  return
    local:result($ev, '',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
				)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="25">
<Описание>Для мероприятия ПЕРЕИМЕНОВАНИЕ обязательно должны быть заполнены элементы «ЕФС:РегНомер1» и «ЕФС:РегНомер2»</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $ev in $event
  let $zl := $ev/ancestor::ЗЛ
  let $snils := $zl/УТ:СНИЛС
  let $fio := $zl/УТ:ФИО
  let $type := $ev/ЕФС:Вид
  where
    $type = '3'
    and not($ev/ЕФС:РегНомер1) and not($ev/ЕФС:РегНомер2)
  return
    local:result($ev, '',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
				)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="26">
<Описание>Один из элементов «ЕФС:РегНомер1» или «ЕФС:РегНомер2» должен быть равен элементу ЕФС:РегНомер блока «Страхователь» или «СтраховательЗаКоторого»</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $ex in $info
  let $regNum1 := $ex/Страхователь/ЕФС:РегНомер
  let $regNum2 := $ex/СтраховательЗаКоторого/ЕФС:РегНомер
  for $ev in $event
  let $zl := $ev/ancestor::ЗЛ
  let $snils := $zl/УТ:СНИЛС
  let $fio := $zl/УТ:ФИО
  let $regNumber1 := $ev/ЕФС:РегНомер1
  let $regNumber2 := $ev/ЕФС:РегНомер2
  where ($regNumber1 or $regNumber2) and not($regNum1 = $regNumber1 or $regNum2 = $regNumber1)
    and not($regNum1 = $regNumber2 or $regNum2 = $regNumber2)
  return
    local:result($ev, '',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
				)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
