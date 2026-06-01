declare default element namespace 'http://пф.рф/ЕФС-1/2022-09-22';
declare namespace УТ = "http://пф.рф/УТ/2017-08-21";
declare namespace ЕФС = "http://пф.рф/ВС/ЕФС/2022-09-22";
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
<БлокПроверок ID="ВС.ЕФС-ОСС.1" name="Блок проверок ОСС документа ЕФС-1">
<Проверка ID="1">
<Описание>Если элемент «Тип» блока «ОблБаза» принимает значение «1», то блок «ОсновнойВЭД» может появляться только один раз и блок «СКЕ» обязателен для заполнения</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $ex in $info/ОСС/РССВ/ОблБаза
  where
    $ex/Тип = ('1')
    and
      ((not(exists($ex/СКЕ))) or (count($ex/ОсновнойВЭД) > 1))
  return
    local:result($ex, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Если элемент 'Тип' блока 'ОблБаза' принимает значение '2' или '3', то блок 'ОсновнойВЭД' может появляться неограниченное количество раз и блок 'СКЕ' должен отсутствовать.</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $ex in $info/ОСС/РССВ/ОблБаза
  where
    $ex/Тип = ('2', '3')
    and
      exists($ex/СКЕ)
  return
    local:result($ex, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>Если блок «ОблБаза» отсутствует, то элементы «СтраховойТариф», «СкидкаТариф», «НадбавкаТариф» и «ТарифУчСкидНадб» должны быть обязательно заполнены</Описание>
<РезультатЗапроса>
{

local:getResult(
for $rssv in $info/ОСС/РССВ
where not($rssv/ОблБаза) and (not($rssv/СтраховойТариф) or not($rssv/СкидкаТариф) or not($rssv/НадбавкаТариф) or not($rssv/ТарифУчСкидНадб))
return local:result($rssv, '', '','')
)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
</БлокПроверок>
