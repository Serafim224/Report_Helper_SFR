declare default element namespace 'http://пф.рф/ЕФС-1/2024-01-01';
declare namespace УТ = "http://пф.рф/УТ/2017-08-21";
declare namespace ЕФС = "http://пф.рф/ВС/ЕФС/2024-01-01";
declare namespace ВС = "http://пф.рф/ВС/типы/2017-10-23";
declare namespace АФ = "http://пф.рф/АФ/2018-12-07";
declare namespace КВАФ = "http://пф.рф/АФ";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare variable $info:=$root/ЕФС-1;
declare variable $szv:=$info/СЗВ/ЗЛ/СЗВ-СТАЖ;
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
<БлокПроверок ID="ВС.ЕФС-ДСВ.1" name="Блок проверок информации подраздела 1.1.3.3 документа ЕФС-1">
<Проверка ID="1">
<Описание>Если указан элемент ‘СуммаВсегоДСВРаботника’, то в блоке ‘РеестрДСВ/ЗЛ’ может быть указано значение элемента ‘СуммаДСВРаботника’. Если указан элемент ‘СуммаВсегоВзносовРаботодателя’, то в блоке ‘РеестрДСВ’/’ЗЛ’, то может быть указано значение элемента ‘СуммаВзносовРаботодателя’</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $e in $info/СЗВ/ДСВ
  return
    for $ex in $e/РеестрДСВ/ЗЛ
    let $case1 :=
      not(local:isEmpty($ex/СуммаДСВРаботника))
      and
        local:isEmpty($e/СуммаВсегоДСВРаботника)
    let $case2 :=
      not(local:isEmpty($ex/СуммаВзносовРаботодателя))
      and
        local:isEmpty($e/СуммаВсегоВзносовРаботодателя)
    where
      $case1 or $case2
    return
      local:result($ex, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Значение элемента ‘СуммаВсегоДСВРаботника’ блока ‘ДСВ’ должно быть равно сумме значений элементов ‘СуммаДСВРаботника’ всех блоков ‘ЗЛ’</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $e in $info/СЗВ/ДСВ
  let $s := $e/СуммаВсегоДСВРаботника
  let $c := $e/РеестрДСВ/ЗЛ/СуммаДСВРаботника
  where
    not(local:isEmpty($s))
    and
      not(xs:float($s) = xs:float(sum($c)))
  return
    local:result($e, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>Значение элемента ‘СуммаВсегоВзносовРаботодателя’ блока ‘ДСВ’ должно быть равно сумме значений элементов ‘СуммаВзносовРаботодателя’ всех блоков ‘ЗЛ’</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $e in $info/СЗВ/ДСВ
  let $s := $e/СуммаВсегоВзносовРаботодателя
  let $c := $e/РеестрДСВ/ЗЛ/СуммаВзносовРаботодателя
  where
    not(local:isEmpty($s))
    and
      not(xs:float($s) = xs:float(sum($c)))
  return
    local:result($e, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>Блоки ‘ЗЛ’ должны быть уникальны по значению элемента ‘СНИЛС’</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $e in $info/СЗВ/ДСВ
  let $seq :=
    for $ex in $e/РеестрДСВ/ЗЛ/УТ:СНИЛС
    return
      $ex
  where
    not(count(distinct-values($seq)) = count($seq))
  return
    local:result($e, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>Элементы ‘СуммаДСВРаботника’ и ‘СуммаВзносовРаботодателя’ блока ‘ДСВ’ должны быть больше 0</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $e in $info/СЗВ/ДСВ/РеестрДСВ/ЗЛ
  let $el1 := $e/СуммаДСВРаботника
  let $el2 := $e/СуммаВзносовРаботодателя
  where
    (not(local:isEmpty($el1)) and not(xs:float($el1) > 0))
    or
      (not(local:isEmpty($el2)) and not(xs:float($el2) > 0))
  return
    local:result($e, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>Значение элемента ‘Дата’ блока ‘Реквизиты’ должно быть больше или должен быть равен 01.01.2023 и не превышать значение элемента ‘ДатаЗаполнения’ документа ЕФС-1</Описание>
<РезультатЗапроса>
{

local:getResult(
  let $limit := xs:date('2023-01-01')
  for $e in $info
  let $date := $e/ДатаЗаполнения
  return
    for $ex in $e/СЗВ/ДСВ/ПлатежноеПоручение/Реквизиты/Дата
    where
      xs:date($ex) < $limit
      or
        xs:date($ex) > xs:date($date)
    return
      local:result($ex, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="7">
<Описание>Значение элемента ‘ДатаИсполнения’ блока ‘Платежное поручение’ должно быть больше или должен быть равен 01.01.2023 и не превышать значение элемента ‘ДатаЗаполнения’ документа ЕФС-1</Описание>
<РезультатЗапроса>
{

local:getResult(
  let $limit := xs:date('2023-01-01')
  for $e in $info
  let $date := $e/ДатаЗаполнения
  return
    for $ex in $e/СЗВ/ДСВ/ПлатежноеПоручение/ДатаИсполнения
    where
      xs:date($ex) < $limit
      or
        xs:date($ex) > xs:date($date)
    return
      local:result($ex, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="8">
<Описание>Значение элемента ‘ДатаИсполнения’ блока ‘Платежное поручение’ должно быть больше или должен быть равен значению элемента ‘Дата’ блока ‘Реквизиты’</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $ex in $info/СЗВ/ДСВ/ПлатежноеПоручение
  where
    xs:date($ex/ДатаИсполнения) < xs:date($ex/Реквизиты/Дата)
  return
    local:result($ex, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="9">
<Описание>Не допускается наличие в подразделе 3 дубликата элементов ’Номер’ и ’ДатаИсполнения’ блока ’ПлатежноеПоручение’</Описание>
<РезультатЗапроса>
{

local:getResult(
    for $e in $info/СЗВ
    let $value :=
    for $ex in $e/ДСВ
    return
    xs:string(concat(($ex/ПлатежноеПоручение/Реквизиты/Номер),($ex/ПлатежноеПоручение/ДатаИсполнения)))
    let $c1 := count($info/СЗВ/ДСВ)
    let $c2 := count(distinct-values($value))
    where $c1 != $c2
    return
     local:result($e,'','','')
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
