declare default element namespace 'http://пф.рф/АДВ-1/2022-03-23';
declare namespace УТ = "http://пф.рф/УТ/2022-07-14";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare variable $anketa:=$root/АДВ-1;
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
<БлокПроверок ID="ВСЗЛ.АЗ.1" name="Блок унифицированных проверок сведений об актовой записи">
<Проверка ID="1">
<Описание>Элемент 'Номер' блока 'Актовая запись' должен содержать 21 арабскую цифру, если элемент 'Дата' блока 'Актовая запись' позже либо равен 01.10.2018</Описание>
<РезультатЗапроса>
{

local:getResult(
  let $rec := $anketa//АктоваяЗапись/РеквизитыДокумента
  where xs:date($rec/УТ:Дата) >= xs:date('2018-10-01')
    and not(matches($rec/УТ:Номер, "\d{21}"))
  return
    local:result($anketa, '', '', local:info($anketa))
)
}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>При указании в элементе 'Вид документа' значения 'СВИД О РОЖД', блок 'Актовая запись' должен быть заполнен</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $a in $anketa
  where $a//УдостоверяющийДокумент/УТ:Тип = 'СВИД О РОЖД'
    and local:isEmpty($a//АктоваяЗапись)
  return
    local:result($a, '', '', local:info($a))
)
}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>Если Дата рождения ранее 30.12.2021 то блок 'Удостоверяющий документ' должен быть заполнен обязательно, а если Дата рождения 30.12.2021 или позднее, то должен быть заполнен хотя бы один из блоков 'Удостоверяющий документ' или 'Актовая запись'</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $a in $anketa
  let $udoc := $a//УдостоверяющийДокумент
  let $rec := $a//АктоваяЗапись
  let $date := $a//УТ:ДатаРождения
  where (($date < '2021-12-30') and local:isEmpty($udoc))
    or (($date >= '2021-12-30') and (local:isEmpty($udoc) and local:isEmpty($rec)))
  return
    local:result($a, '', '', local:info($a))
)
}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>Элемент 'Номер' блока 'Актовая запись' не должен содержать более 21 символа</Описание>
<РезультатЗапроса>
{

local:getResult(
  let $rec := $anketa//АктоваяЗапись/РеквизитыДокумента
  where string-length(normalize-space($rec/УТ:Номер))>21
  return
    local:result($anketa, '', '', local:info($anketa))
)
}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
</БлокПроверок>
