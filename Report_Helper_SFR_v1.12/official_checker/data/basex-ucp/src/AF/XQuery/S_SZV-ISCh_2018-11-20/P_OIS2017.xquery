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
declare variable $dateFill:=$odv/ДатаЗаполнения;
declare variable $years:=$root//ОтчетныйПериод/Год;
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
declare function local:all-whitespace($arg as xs:string?) as xs:boolean
{
normalize-space($arg) = ''
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
<БлокПроверок ID="ВС.ОИС2017.1" name="Блок общих проверок документов ИС2017">
<Проверка ID="1">
<Описание>'Дата заполнения документа' не должна быть позже текущей даты</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $limitDate := xs:date(current-dateTime() + xs:dayTimeDuration('PT9H'))
					return if ($dateFill <= $limitDate) then ()
					else local:result(
						local:nodePosition($dateFill),
						concat('Раньше или равна ', substring(xs:string(current-date()), 1, 10)),
						'','')
				)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>ФИО руководителя должно быть указано, и в расшифровке подписи должно быть заполнено хотя бы одно из полей: 'Фамилия' или 'Имя'</Описание>
<РезультатЗапроса>
{
local:getResult(
					if ($odv/Руководитель/ФИО[УТ:Фамилия] or $odv/Руководитель/ФИО[УТ:Имя]) then ()
					else
						local:result(local:nodePosition($odv/Руководитель/ФИО), '', '', '')
				)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>Год отчетного периода, за который подаются сведения, не может быть позже текущего календарного года</Описание>
<РезультатЗапроса>
{
local:getResult(
					if (count($years) > 0) then
						let $limitDate := xs:date(current-dateTime() + xs:dayTimeDuration('PT9H'))
						for $year in $years
							return if ($year <= year-from-date($limitDate)) then ()
							else local:result(local:nodePosition($year), '', '', '')
					else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>

