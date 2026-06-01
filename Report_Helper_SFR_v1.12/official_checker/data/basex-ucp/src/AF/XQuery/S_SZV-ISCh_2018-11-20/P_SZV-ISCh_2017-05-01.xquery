declare default element namespace 'http://пф.рф/ВС/СЗВ-ИСХ/2018-11-20';
declare namespace УТ = "http://пф.рф/УТ/2017-08-21";
declare namespace АФ = "http://пф.рф/АФ/2017-08-21";
declare namespace ВС = "http://пф.рф/ВС/типы/2017-10-23";
declare namespace ИС = "http://пф.рф/ВС/ИС/типы/2018-11-20";
declare namespace РВ = "http://пф.рф/ВС/РВ/типы/2017-12-27";
declare namespace КВАФ = "http://пф.рф/АФ";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare variable $odv:=$root/ОДВ-1;
declare variable $szv:=$root/СЗВ-ИСХ;
declare function local:nodeIndex($nodes as node()*, $nodeToFind as node()) as xs:integer
{

				for $seq in (1 to count($nodes))
				return $seq[$nodes[$seq] is $nodeToFind]
			
};
declare function local:nodePosition($node as node()?) as node()
{

				element {xs:QName("Результат")}
				{
					(:string-join(
							for $ancestor in $node/ancestor-or-self::*
							let $sibsOfSameName := $ancestor/preceding-sibling::*[name()=name($ancestor)]
							let $followingSibling := $ancestor/following-sibling::*[name()=name($ancestor)]
							return concat(name($ancestor),
								if (count($sibsOfSameName) = 0 and count($followingSibling) = 0) then '' else concat('[',count($sibsOfSameName) + 1,']')),
								'/'
						):)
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
declare function local:numberNaN($val) as xs:double
{

				let $result := if (not(exists($val)) or local:all-whitespace(string($val))) then local:result('0','','','') else number($val)
				return $result
			
};
declare function local:getLastMonthSequenceFromReportPeriod($code as xs:integer, $year as xs:integer) as xs:anyAtomicType*
{

				if ($year >= 2011 and $year <= 2013) then
					if ($code = 1) then ('Янв', 'Фев', 'Мрт')
					else if ($code = 2) then ('Апр', 'Май', 'Июн')
					else if ($code = 3) then ('Июл', 'Авг', 'Сен')
					else ('Окт', 'Нбр', 'Дек')
				else
					if ($year >= 2014 and $year <= 2016) then
						if ($code = 3) then ('Янв', 'Фев', 'Мрт')
						else if ($code = 6) then ('Апр', 'Май', 'Июн')
						else if ($code = 9) then ('Июл', 'Авг', 'Сен')
						else if ($code = 0) then ('Окт', 'Нбр', 'Дек')
						else ('Окт', 'Нбр', 'Дек')
					else
						('Окт', 'Нбр', 'Дек')
			
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
<БлокПроверок ID="ВС.СЗВ-ИСХ_2017-05-01.1" name="Блок проверок документа Сведения о заработке (вознаграждении) доходе, сумме выплат и иных вознаграждений, начисленных и уплаченных страховых взносах, о периодах трудовой и иной деятельности, засчитываемых в страховой стаж застрахованного лица, применяемые с 01.05.2017">
<Проверка ID="1">
<Описание>Если 'Год отчетного периода, за который подаются сведения' формы СЗВ-ИСХ равен 2001, то в блоке 'Сведения о начисленных страховых взносах' раздела 5 формы СЗВ-ИСХ заполняется поле 'Сумма начисленных страховых взносов по тарифу', остальные поля не заполняются</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if ($s/ОтчетныйПериод/Год = 2001) then
							if (not(local:notExistsOrEmpty($s/Начисления))) then
								if (count($s/Начисления/child::*) = 1 and local-name($s/Начисления/child::*[1]) = 'СВпоТарифу') then ()
								else local:result(local:nodePosition($s/Начисления),'','','')
							else ()
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Если 'Год отчетного периода, за который подаются сведения' формы СЗВ-ИСХ принимает значение из интервала [2002, 2013], то в блоке 'Сведения о начисленных страховых взносах' раздела 5 формы СЗВ-ИСХ заполняются поля 'Сумма начисленных страховых взносов на страховую пенсию', 'Сумма начисленных страховых взносов накопительную пенсию' и 'Сумма начисленных страховых взносов по дополнительному тарифу', остальные поля не заполняются</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if ($s/ОтчетныйПериод/Год >= 2002 and $s/ОтчетныйПериод/Год <= 2013) then
							if (not(local:notExistsOrEmpty($s/Начисления))) then
								if (count($s/Начисления/child::*) = 3 and local-name($s/Начисления/child::*[1]) = 'СВпоДопТарифу' and local-name($s/Начисления/child::*[2]) = 'Страховая' and
									local-name($s/Начисления/child::*[3]) = 'Накопительная') then ()
								else local:result(local:nodePosition($s/Начисления),'','','')
							else ()
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>Если форма СЗВ-ИСХ содержит категорию ЗЛ 'ИП', 'ДП' или 'СДП', то не должен быть заполнен Раздел 6 'Сведения об уплаченных страховых взносах (для отчетных периодов 2010-2013 гг.)'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/Выплаты/descendant::*[Категория = "ИП" or Категория = "ДП" or Категория = "СДП"]) > 0) then
							if (not(local:notExistsOrEmpty($s/Уплата))) then local:result(local:nodePosition($s/Уплата),'','','')
							else ()
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>Если форма СЗВ-ИСХ содержит категорию ЗЛ 'ИП', 'ДП' или 'СДП', то не должен быть заполнен Раздел 7. 'Сведения о сумме выплат и иных вознаграждений в пользу физического лица, занятого на соответствующих видах работ, с которых начислены страховые взносы по дополнительному тарифу'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if (count($s/Выплаты/descendant::*[Категория = "ИП" or Категория = "ДП" or Категория = "СДП"]) > 0) then
							if (not(local:notExistsOrEmpty($s/ВыплатыДТ))) then local:result(local:nodePosition($s/ВыплатыДТ),'','','')
							else ()
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>

