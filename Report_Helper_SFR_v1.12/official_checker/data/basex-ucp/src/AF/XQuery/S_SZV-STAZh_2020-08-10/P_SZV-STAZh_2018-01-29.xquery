declare default element namespace 'http://пф.рф/СЗВ-СТАЖ/2020-08-10';
declare namespace УТ = "http://пф.рф/УТ/2017-08-21";
declare namespace АФ = "http://пф.рф/АФ/2017-08-21";
declare namespace ВС = "http://пф.рф/ВС/типы/2017-10-23";
declare namespace ИС = "http://пф.рф/ВС/ИС/2020-08-10";
declare namespace КВАФ = "http://пф.рф/АФ";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare variable $odv:=$root/ОДВ-1;
declare variable $szv:=$root/СЗВ-СТАЖ;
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
declare function local:getFIO($fio) as xs:string
{

				concat($fio/УТ:Фамилия, ' ', $fio/УТ:Имя, if (local:isEmpty($fio/УТ:Отчество)) then '' else concat(' ', $fio/УТ:Отчество))
			
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
<БлокПроверок ID="ВС.СЗВ-СТАЖ_2018-01-29.1" name="Блок проверок документа Сведения о страховом стаже застрахованного лица для формата от 2018-01-29">
<Проверка ID="1">
<Описание>Если последний из стажевых периодов имеет БЕЗР, то не может быть указана дата увольнения 31.12.ХХХХ</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $zl in $szv/ЗЛ
						return if ($zl/СтажевыйПериод[last()]/КатегорияЗЛ = 'БЕЗР') then
							if ($zl[ДатаУвольнения]) then
								local:result(
									local:nodePosition($zl/ДатаУвольнения),
									'Дата увольнения должна отсутствовать',
									'СНИЛС, ФИО',
									concat($zl/СНИЛС, ', ', local:getFIO($zl/ФИО))
								)
							else ()
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>СНИЛС в блоке 'Сведения о периодах работы по одному застрахованному лицу' (блок 'ЗЛ') не должен повторяться</Описание>
<РезультатЗапроса>
{
local:getResult(
					if (count($szv/ЗЛ/СНИЛС) = count(distinct-values($szv/ЗЛ/СНИЛС))) then ()
					else local:result(local:nodePosition($szv),'','','')
				)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>Сочетание СНИЛС + ФИО в блоке 'Сведения о периодах работы по одному застрахованному лицу' (блок 'ЗЛ') не должно повторяться</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $seq := ()
					return if (
							count(distinct-values(
								for $zl in $szv/ЗЛ
									return insert-before($seq,1,concat($zl/СНИЛС,'|',local:getFIO($zl/ФИО)))
							)) = count($szv/ЗЛ)
						) then () else local:result(local:nodePosition($szv),'','','')
				)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
</БлокПроверок>

