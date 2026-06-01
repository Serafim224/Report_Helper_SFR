declare default element namespace 'http://пф.рф/СЗВ-ДСО/2022-07-08';
declare namespace УТ = "http://пф.рф/УТ/2017-08-21";
declare namespace АФ = "http://пф.рф/АФ/2018-12-07";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare variable $info:=$root/СЗВ-ДСО;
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
if (count($namespaces) > 0) then local:replacePathWithPrefixes(replace($path, replace($namespaces[1], '(\.|\[|\]|\\|\||\-|\^|\$|\?|\*|\+|\{|\}|\(|\))', '\\$1'), if (normalize-space($prefixes[1]) = '') then '' else concat($prefixes[1], ':')), $namespaces[position() > 1], $prefixes[position() > 1]) else $path
};
declare function local:isEmpty($e) as xs:boolean
{
empty($e) or normalize-space($e) = ''
};
<БлокПроверок ID="ВС.СЗВ-ДСО.1" name="Блок проверок документов по форме СЗВ-ДСО">
<Проверка ID="1">
<Описание>Если тип формы принимает значение «Исходная», то блок «КоррОтмПериод» должен отсутствовать</Описание>
<РезультатЗапроса>
{

(: require "$info" :)	
local:getResult(
	for $ex in $info
	where
  	  $ex/ТипСведений = 'ИСХД'
	and
	  not(local:isEmpty($ex/КоррОтмПериод))
	return
	  local:result($ex, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Если тип формы принимает значение «Корректирующая» или «Отменяющая», то обязательно должен быть заполнен блок «КоррОтмПериод»</Описание>
<РезультатЗапроса>
{

(: require "$info" :)				
local:getResult(
	for $ex in $info
	  where
		$ex/ТипСведений = ('КОРР', 'ОТМН')
		and
		  local:isEmpty($ex/КоррОтмПериод)
	  return
		local:result($ex, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>Если тип формы принимает значение «Исходная», «Корректирующая» или «Назначение доплаты к пенсии», то обязательно должны быть заполнены элемент «КодДСО», блок «ДСОЛ» или блок «ДСОУ» и блок «СведенияОЗаработке»</Описание>
<РезультатЗапроса>
{

(: require "$info" :)				
local:getResult(
	for $ex in $info
	where
	  $ex/ТипСведений = ('ИСХД', 'КОРР', 'ПЕНС')	
	return
  	  for $zl in $ex/ЗЛ
	  where
	    not($zl/КодДСО and $zl/СведенияОЗаработке and ($zl/ПериодыДСО/ДСОЛ or $zl/ПериодыДСО/ДСОУ))
	  return
	    local:result($zl, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>Если тип формы принимает значение «Назначение доплаты к пенсии», то даты периода работы должны быть в пределах от даты начала отчетного периода до текущей даты</Описание>
<РезультатЗапроса>
{

(: require "$info" :)
local:getResult(
	for $ex in $info
	  let $cur := adjust-date-to-timezone(current-date(), ())
      let $start := xs:date(string-join(($ex/Год, '01', '01'), '-'))
	where
	  $ex/ТипСведений = 'ПЕНС'
	return
  	  for $p in $ex/ЗЛ//*[УТ:С]
	    let $from := xs:date($p/УТ:С)
	    let $to := xs:date($p/УТ:По)
	  where
	    $from < $start or $from > $cur
	  or
		$to < $start or $to > $cur
	  return
	    local:result($p, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>Год отчетного периода, за который подаются сведения, не может быть позже текущего календарного года и ранее 1950 года</Описание>
<РезультатЗапроса>
{

(: require "$info" :)
local:getResult(
		for $ex in $info
		let $limitDate := xs:date(current-dateTime())
		let $year := ($ex/Год)
			where 
			$year > year-from-date($limitDate) or $year < 1950
		return
	    local:result($year, '', '', '')
)
				}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>Если в элементе «КодДСО» указано значение «ДСОЛ», то должен быть заполнен только блок «ДСОЛ»; если в элементе «КодДСО» указано значение «ДСОУ», то должен быть заполнен только блок «ДСОУ»</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $i in $info
  return
    for $z in $i/ЗЛ
    return
      for $p in $z/ПериодыДСО
      where ($z/КодДСО = 'ДСОУ' and ($p/ДСОЛ)) or ($z/КодДСО = 'ДСОЛ' and ($p/ДСОУ))
      return
        local:result($p, '', '', '')
)

				}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="7">
<Описание>При представлении сведений с типом формы «Исходная» или «Назначение доплаты к пенсии» даты периода работы должны находиться в пределах отчетного периода, указанного в поле «Отчетный период», при представлении сведений с типом формы «Корректирующая» или «Отменяющая» даты периода работы должны находиться в пределах отчетного периода, указанного в поле «КоррОтмПериод»</Описание>
<РезультатЗапроса>
{

(: require "$info" :)
local:getResult(
	for $ex in $info
	  let $year :=  if ($ex/ТипСведений = ('КОРР', 'ОТМН')) then ($ex/КоррОтмПериод)
	  else if ($ex/ТипСведений = ('ИСХД', 'ПЕНС')) then ($ex/Год)
	  else()
	  
      let $b := string-join(($year, '01', '01'), '-')
      let $e := string-join(($year, '12', '31'), '-')
	where
	  $ex/ТипСведений = ('ИСХД', 'КОРР', 'ОТМН', 'ПЕНС')	
	return
  	  for $p in $ex/ЗЛ//*[УТ:С]
	    let $from := $p/УТ:С
	    let $to := $p/УТ:По
	  where
	    $from < $b or $from > $e
	  or
		$to < $b or $to > $e
	  return
	    local:result($p, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="8">
<Описание>В блоке «Период работы» дата «по дд.мм.гггг» не может быть позже текущей даты</Описание>
<РезультатЗапроса>
{

(: require "$info" :)
local:getResult(
	for $ex in $info/ЗЛ
	  let $dates :=  $ex//УТ:По
	  let $current-date := xs:date(current-date())
	  for $date in $dates
		let $date-value := xs:date($date)
		where $date-value >= $current-date
	  return
	    local:result($date, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="9">
<Описание>В блоке «Период работы» дата «с дд.мм.гггг» не может быть позже даты «по дд.мм.гггг»</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $i in $info
  return
    for $z in $i/ЗЛ
    return
      for $p in $z/ПериодыДСО//*[УТ:С]
      where $p/УТ:С > $p/УТ:По
      return
        local:result($p, '', '', '')
)
}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="10">
<Описание>При заполнении нескольких периодов работы в одном календарном году дата начала последующего периода должна быть больше даты конца предыдущего периода</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $i in $info
  return
    for $z in $i/ЗЛ
    return
      for $p in $z/ПериодыДСО/ДСОЛ|$z/ПериодыДСО/ДСОУ
	  let $pName := name($p)
      for $s in $p/following-sibling::ДСОЛ|$p/following-sibling::ДСОУ
      where ($pName = 'ДСОЛ' and $p//Период/parent::*/name() = $s//Период/parent::*/name() and $p//Период/УТ:По >= $s//Период/УТ:С) or ($pName = 'ДСОУ' and $p//УТ:По//parent::*/name() = $s//УТ:С//parent::*/name() and $p//УТ:По >= $s//УТ:С)
      return
        local:result($s, '', '', '')
)

				}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="11">
<Описание>В блоке «Налет часов» значение элемента «Часы» не может превышать 8760</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $i in $info
  return
    for $z in $i/ЗЛ
    return
      for $p in $z/ПериодыДСО/ДСОЛ
		return if(xs:integer($p//Налет/Часы) > 8760) 
		then local:result($p, '', '', '')
		else
		for $s in $p/following-sibling::ДСОЛ
          let $hours := sum(($p//Налет/Часы, $s//Налет/Часы) ! xs:integer(.))
          where ($p//Период/parent::*/name() != $s//Период/parent::*/name() and $p//Период/УТ:С = $s//Период/УТ:С  and $p//Период/УТ:По = $s//Период/УТ:По and $hours > 8760)
        return local:result($p, '8760', local:nodePosition($s), $hours)
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="13">
<Описание>«Дата заполнения документа» не должна быть позже текущей даты</Описание>
<РезультатЗапроса>
{

					
(: require "$info" :)
local:getResult(
		for $ex in $info
		let $limitDate := xs:date(current-dateTime())
		let $year := ($ex/ДатаЗаполнения)
			where 
				$year > $limitDate
		return
	    local:result($year, '', '', '')
)
				}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="14">
<Описание>В блоке «СведенияОЗаработке» значение элемента «Итого» должно быть равно сумме значений элементов «Сумма» блока «За месяц»</Описание>
<РезультатЗапроса>
{

					
(: require "$info" :)
local:getResult(
		for $ex in $info/ЗЛ/СведенияОЗаработке
		let $amount := sum(
		for $value in $ex/ЗаМесяц/Сумма
		return xs:decimal($value))
		let $total := $ex/Итого
			where 
				not($total = $amount)
		return
	    local:result($ex, '', '', '')
)
				}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="15">
<Описание>Если тип формы принимает значение «Отменяющая», то элемент «КодДСО», блок «ДСОЛ», блок «ДСОУ» и блок «СведенияОЗаработке» должны быть не заполнены</Описание>
<РезультатЗапроса>
{

(: require "$info" :)				
local:getResult(
	for $ex in $info
	where
	  $ex/ТипСведений = 'ОТМН'
	return
  	  for $zl in $ex/ЗЛ
		let $errorNodes := ($zl/КодДСО, $zl/СведенияОЗаработке, $zl/ПериодыДСО/ДСОЛ, $zl/ПериодыДСО/ДСОУ)
		for $errorNode in $errorNodes
			where not(empty($errorNode))
	  return
	    local:result($errorNode, '', '', '')
)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="16">
<Описание>Неверно указан регистрационный номер работодателя</Описание>
<РезультатЗапроса>
{

(: require "$info" :)
local:getResult(
	for $elem in $info
	let $regNumber1 := $elem/Работодатель/РегНомер
	let $regNumber2 := $elem/РаботодательЗаКоторого/РегНомер
		where $regNumber2 and matches($regNumber1, '^\d{3}-\d{3}-\d{6}$') and
		not(matches($regNumber2, '^\d{3}-\d{3}-\d{6}$'))
	return local:result($regNumber1,'','','')
)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
</БлокПроверок>
