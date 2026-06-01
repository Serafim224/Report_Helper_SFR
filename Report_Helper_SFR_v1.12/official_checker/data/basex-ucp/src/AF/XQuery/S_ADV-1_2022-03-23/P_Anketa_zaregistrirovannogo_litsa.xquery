declare default element namespace 'http://пф.рф/АДВ-1/2022-03-23';
declare namespace УТ = "http://пф.рф/УТ/2022-07-14";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare variable $anketa:=$root/АДВ-1;
declare variable $fio:=$anketa/УТ:ФИО;
declare function local:getResult($r as item()*) as item()*
{
if ($r) then $r else <Результат>0</Результат>
};
declare function local:result($node as node()?, $expected as xs:anyAtomicType, $name as xs:string, $value as xs:anyAtomicType) as node()
{
<Результат><ПутьДоЭлемента>{local:nodePosition($node)}</ПутьДоЭлемента><ОжидаемоеЗначение>{$expected}</ОжидаемоеЗначение><Объект><Наименование>{$name}</Наименование><Значение>{$value}</Значение></Объект></Результат>
};
declare function local:nodePosition($node as node()?) as node()
{
element
{ xs:QName("Результат")}
{
string-join(
   for $ancestor in $node/ancestor-or-self::*
       let $sibsOfSameName := $ancestor/preceding-sibling::*[name() = name($ancestor)]
       let $followingSibling := $ancestor/following-sibling::*[name() = name($ancestor)]
       return concat(name($ancestor),
          if (count($sibsOfSameName) = 0 and count($followingSibling) = 0) then '' else concat('[', count($sibsOfSameName) + 1, ']')
          ), '/')
}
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
<БлокПроверок ID="ВСЗЛ.АЗЛ.1" name="Проверки анкет и запросов зарегистрированных лиц">
<Проверка ID="5">
<Описание>'Дата заполнения' должна быть больше или равна 'Дата рождения' </Описание>
<РезультатЗапроса>
{

local:getResult(
  for $a in $anketa
  where $a/УТ:ДатаРождения > $a/ДатаЗаполнения
  return
    local:result($a, '', '', local:info($a))
)
}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>'Дата заполнения' должна быть больше либо равна 'Дата выдачи' блока 'Удостоверяющий документ'</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $a in $anketa
  where $a/УТ:УдостоверяющийДокумент/УТ:ДатаВыдачи > $a/ДатаЗаполнения
  return
    local:result($a, '', '', local:info($a))
)
}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>

