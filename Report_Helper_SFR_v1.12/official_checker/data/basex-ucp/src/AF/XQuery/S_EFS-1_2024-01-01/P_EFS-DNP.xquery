declare default element namespace 'http://пф.рф/ЕФС-1/2024-01-01';
declare namespace УТ = "http://пф.рф/УТ/2017-08-21";
declare namespace ЕФС = "http://пф.рф/ВС/ЕФС/2024-01-01";
declare namespace ВС = "http://пф.рф/ВС/типы/2017-10-23";
declare namespace АФ = "http://пф.рф/АФ/2018-12-07";
declare namespace КВАФ = "http://пф.рф/АФ";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare variable $info:=$root/ЕФС-1;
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
<БлокПроверок ID="ВС.ЕФС-ДНП.1" name="Блок проверок ДНП документа ЕФС-1">
<Проверка ID="1">
<Описание>Если тип формы принимает значение ‘корректирующая’ или ‘отменяющая’, то обязательно должен быть заполнен год, за который отменяются (корректируются) сведения</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $ex in $info/СЗВ/ДНП
  where
    $ex/Тип = ('2', '3')
    and
      local:isEmpty($ex/КоррОтмПериод)
  return
    local:result($ex, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Если тип формы принимает значение ‘исходная’, то блок КоррОтмПериод должен отсутствовать</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $ex in $info/СЗВ/ДНП
  where
    $ex/Тип = '1'
    and
      not(local:isEmpty($ex/КоррОтмПериод))
  return
    local:result($ex, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>Если тип сведений в Подразделе 2 принимает значение отличное от «Отменяющая» сведения об основании досрочного назначения пенсии должны быть заполнены</Описание>
<РезультатЗапроса>
{

(: require "$szv" :)
local:getResult(
  for $ex in $info/СЗВ/ДНП
    where (not($ex/ОснованиеДНП) or (not($ex/ЕФС:ВсегоШтат) and not($ex/ЕФС:ВсегоФакт)))  and  ($ex/Тип != 3)
    return
      local:result($ex, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>Если представлен подраздел 2 (блок ДНП) с типом сведений 'исходная', то за этот же отчетный период должен быть представлен подраздел 1.2 (блок СЗВ-СТАЖ) с типом сведений 'исходная', в котором заполнен хотя бы один из элементов блока 'Сведения об особых условиях труда' или блока 'Сведения об условиях досрочного назначения пенсии'</Описание>
<РезультатЗапроса>
{

(: require "$szv" :)
local:getResult(
  for $ex in $info/СЗВ
  let $dtype := $ex/ДНП/Тип
  let $dyear := $ex/ДНП/ОтчетныйПериод
  where $dtype = '1'
  return
  if (empty($ex/ЗЛ/СЗВ-СТАЖ)) then
    local:result($ex, '', '', '')
  else
    if (some $st in $ex/ЗЛ/СЗВ-СТАЖ satisfies
        let $syear := $st/ОтчетныйПериод
        let $checkParameter := $st/Тип = '1' and $syear = $dyear and ($st/СтажевыйПериод/ЛьготныйСтаж/ЕФС:ОУТ or $st/СтажевыйПериод/ЛьготныйСтаж/ЕФС:ВЛ)
        return $checkParameter)
    then ()
    else local:result($ex, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>Значение года в поле "ОтчетныйПериод" не может быть ранее 2023 года и не может быть позже текущего года</Описание>
<РезультатЗапроса>
{

(: require "$szv" :)
local:getResult(
  for $ex in $info/СЗВ/ДНП
    let $year := $ex/ОтчетныйПериод
	let $currentDateTime := fn:current-dateTime()
	let $currentYear := xs:integer(fn:format-dateTime($currentDateTime, "[Y]"))
    	where $year > $currentYear or $year < 2023
    return
      local:result($year, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
