declare default element namespace 'http://пф.рф/ЕФС-1/2024-01-01';
declare namespace УТ = "http://пф.рф/УТ/2017-08-21";
declare namespace ЕФС = "http://пф.рф/ВС/ЕФС/2024-01-01";
declare namespace ВС = "http://пф.рф/ВС/типы/2017-10-23";
declare namespace АФ = "http://пф.рф/АФ/2018-12-07";
declare namespace КВАФ = "http://пф.рф/АФ";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare variable $info:=$root/ЕФС-1;
declare variable $writeDate:=$info/ДатаЗаполнения;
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
<БлокПроверок ID="ВС.ЕФС-1.1" name="Блок проверок информации на титульном листе ЕФС-1">
<Проверка ID="1">
<Описание>Код ОКФС должен быть обязательно указан, если заполнен раздел 'Сведения о заработной плате и условиях осуществления деятельности работников государственных (муниципальных) учреждений'</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $ex in $info
  where
    count($ex/СЗВ/ЗЛ/СЗПГос) > 0
    and
      local:isEmpty($ex/Страхователь/ЕФС:ОКФС)
  return
    local:result($ex, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Код ОКОГУ должен быть обязательно указан, если заполнен раздел 'Сведения о заработной плате и условиях осуществления деятельности работников государственных (муниципальных) учреждений'</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $ex in $info
  where
    count($ex/СЗВ/ЗЛ/СЗПГос) > 0
    and
      local:isEmpty($ex/Страхователь/ЕФС:ОКОГУ)
  return
    local:result($ex, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>Код ОКПО должен быть обязательно указан, если заполнен раздел 'Сведения о заработной плате и условиях осуществления деятельности работников государственных (муниципальных) учреждений'</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $ex in $info
  where
    count($ex/СЗВ/ЗЛ/СЗПГос) > 0
    and
      local:isEmpty($ex/Страхователь/ЕФС:ОКПО)
  return
    local:result($ex, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>Дата заполнения не может быть позже текущей даты более чем на 1 день и не может быть ранее 2023 года</Описание>
<РезультатЗапроса>
{

(: require "$writeDate" :)
local:getResult(
  for $ex in $info
  let $date := xs:date($writeDate)
  where
    $date < xs:date('2023-01-01')
    or
    $date > fn:current-date() + xs:dayTimeDuration('P1D')
  return
    local:result($ex, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>Страховой номер зарегистрированного лица должен быть уникальным в пределах подраздела 1 раздела 1</Описание>
<РезультатЗапроса>
{

local:getResult(
for $szv in $info/СЗВ
let $duplicates := for $snils in $szv/ЗЛ/УТ:СНИЛС
	group by $s := $snils
  	where count($snils) > 1
  	return $s
  for $zl in $szv/ЗЛ
	where $zl/УТ:СНИЛС = $duplicates
	return
	local:result($zl, '', 'СНИЛС, ФИО', concat($zl/УТ:СНИЛС, ', ', local:getFIO($zl/УТ:ФИО)))
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>В подразделе 1.3 не могут быть представлены данные с разным типом сведений за один и тот же отчетный период на одно и то же застрахованное лицо</Описание>
<РезультатЗапроса>
{

local:getResult(
let $zl := $info/СЗВ/ЗЛ
for $elem in $zl
return
let $fio := $elem/УТ:ФИО
let $snils := $elem/УТ:СНИЛС
let $nodes := $elem/СЗПГос
for $node at $index in $nodes
let $otherNodes := $nodes[position() ne $index]
where ($node/Тип = ("2", "3") and $otherNodes[./Тип = "1" and ./ОтчетныйПериод = $node/КоррОтмПериод]) 
or ($node/Тип = "3" and $otherNodes[./Тип = "2" and ./КоррОтмПериод = $node/КоррОтмПериод])
return local:result($node, 
    				'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="7">
<Описание>При представлении формы ЕФС-1 обязательно должен быть заполнен хотя бы один из разделов и подразделов формы</Описание>
<РезультатЗапроса>
{

local:getResult(
for $a in $info
where not(exists($info/СЗВ/ЗЛ/СЗВ-ТД))
	and not(exists($info/СЗВ/ЗЛ/СЗВ-СТАЖ))
	and not(exists($info/СЗВ/ЗЛ/СЗПГос))
	and not(exists($info/СЗВ/ДНП))
	and not(exists($info/СЗВ/ДСВ))
    and not(exists($info/ОСС))
   return
    local:result($a, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="8">
<Описание>В блоке «Руководитель», элементы «Фамилия», «Имя», «Отчество», «Должность» не должны состоять из одних пробелов</Описание>
<РезультатЗапроса>
{

local:getResult(
  let $s :=
    ($info/Руководитель/УТ:Должность,
    $info/Руководитель/УТ:ФИО/УТ:Фамилия,
    $info/Руководитель/УТ:ФИО/УТ:Имя,
    $info/Руководитель/УТ:ФИО/УТ:Отчество)
  for $e in $s
    where
      normalize-space($e) = ''
    return
      local:result($e, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="9">
<Описание>Если заполнены сведения в блоке ЗЛ, то обязательно должен быть заполнен хотя бы один из блоков СЗВ-ТД, СЗВ-СТАЖ, СЗПГос</Описание>
<РезультатЗапроса>
{

local:getResult(
let $zl := $info/СЗВ/ЗЛ
for $a in $zl
let $fio := $a/УТ:ФИО
let $snils := $a/УТ:СНИЛС
where not(exists($a/СЗВ-СТАЖ)) and
      not(exists($a/СЗВ-ТД/Заявления/ЗаявлениеОПродолжении)) and
	  not(exists($a/СЗВ-ТД/Заявления/ЗаявлениеОПредоставлении)) and
      not(exists($a/СЗВ-ТД/ТД)) and
      not(exists($a/СЗПГос))
return
    local:result($a, 
    				'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="10">
<Описание>В подразделе 1.2 не могут быть представлены данные с разным типом сведений за один и тот же отчетный период на одно и то же застрахованное лицо</Описание>
<РезультатЗапроса>
{

local:getResult(
let $zl := $info/СЗВ/ЗЛ
for $elem in $zl
return
let $fio := $elem/УТ:ФИО
let $snils := $elem/УТ:СНИЛС
let $nodes := $elem/СЗВ-СТАЖ
for $node at $index in $nodes
let $otherNodes := $nodes[position() ne $index]
where ($node/Тип = ("3", "4") and $otherNodes[./Тип = ("1", "2") and ./ОтчетныйПериод = $node/КоррОтмПериод]) 
or ($node/Тип = "2" and $otherNodes[./Тип = "1" and ./ОтчетныйПериод = $node/ОтчетныйПериод])
or ($node/Тип = "4" and $otherNodes[./Тип = "3" and ./КоррОтмПериод = $node/КоррОтмПериод])
return local:result($node, 
    				'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="11">
<Описание>Неверно указан регистрационный номер страхователя</Описание>
<РезультатЗапроса>
{

local:getResult(
for $elem in $info
let $regNumber1 := $elem/Страхователь/ЕФС:РегНомер
let $regNumber2 := $elem/СтраховательЗаКоторого/ЕФС:РегНомер
	where $regNumber2 and (matches($regNumber1, '^\d{3}-\d{3}-\d{6}$') and matches($regNumber2, '^\d{10}$'))
	return local:result($regNumber1,'','','')
)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="12">
<Описание>В подразделе 1.3 не могут быть представлены данные с одинаковым типом сведений за один и тот же отчетный период на одно и то же застрахованное лицо</Описание>
<РезультатЗапроса>
{

local:getResult(
let $zl := $info/СЗВ/ЗЛ
for $elem in $zl
return
let $fio := $elem/УТ:ФИО
let $snils := $elem/УТ:СНИЛС
let $nodes := $elem/СЗПГос
for $node at $index in $nodes
let $type := $node/Тип
let $otherNodes := $nodes[position() ne $index]
where $otherNodes[./Тип = $type and ./ОтчетныйПериод = $node/КоррОтмПериод]
or $otherNodes[./Тип = $type and ./ОтчетныйПериод = $node/ОтчетныйПериод]
or $otherNodes[./Тип = $type and ./КоррОтмПериод = $node/КоррОтмПериод]
return local:result($node, 
    				'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="13">
<Описание>В подразделе 1.2 не могут быть представлены данные с одинаковым типом сведений за один и тот же отчетный период на одно и то же застрахованное лицо</Описание>
<РезультатЗапроса>
{

local:getResult(
let $zl := $info/СЗВ/ЗЛ
for $elem in $zl
return
let $fio := $elem/УТ:ФИО
let $snils := $elem/УТ:СНИЛС
let $nodes := $elem/СЗВ-СТАЖ
for $node at $index in $nodes
let $type := $node/Тип
let $otherNodes := $nodes[position() ne $index]
where $otherNodes[./Тип = $type and ./ОтчетныйПериод = $node/КоррОтмПериод]
or $otherNodes[./Тип = $type and ./ОтчетныйПериод = $node/ОтчетныйПериод]
or $otherNodes[./Тип = $type and ./КоррОтмПериод = $node/КоррОтмПериод]
return local:result($node, 
    				'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="14">
<Описание>Если ИНН состоит из 12 знаков, то поле «Код категории страхователя – физического лица» обязательно к заполнению</Описание>
<РезультатЗапроса>
{

local:getResult(
for $node in ($info/Страхователь | $info/СтраховательЗаКоторого)
let $inn := $node/УТ:ИНН
let $code := $node/ЕФС:КодКатСтрахФЛ
where string-length($inn) = 12 and not($code)
return local:result($inn,'','','')
)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
</БлокПроверок>
