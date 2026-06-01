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
declare variable $stg:=$szv/СтажевыйПериод;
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
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
<БлокПроверок ID="ВС.ОДВ-1.1" name="Блок проверок документа Форма ОДВ-1">
<Проверка ID="6">
<Описание>'Регистрационный номер в СФР' раздела 1 формы ОДВ-1 и 'Регистрационный номер в СФР', указанный в формах, которые ОДВ-1 сопровождает, должны совпадать</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if ($s/Страхователь/УТ:РегНомер = $odv/Страхователь/УТ:РегНомер) then ()
						else
							local:result(
								local:nodePosition($s/Страхователь/УТ:РегНомер),
								concat('В ОДВ-1: ', $odv/Страхователь/УТ:РегНомер, '; в форме ', $s/Страхователь/УТ:РегНомер),
								'',
								''
							)
				)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="7">
<Описание>'ИНН' раздела 1 формы ОДВ-1 и 'ИНН', указанный в формах, которые ОДВ-1 сопровождает, должны совпадать</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						return if ($s/Страхователь/УТ:ИНН = $odv/Страхователь/УТ:ИНН) then ()
						else
							local:result(
								local:nodePosition($s/Страхователь/УТ:ИНН),
								concat('В ОДВ-1: ', $odv/Страхователь/УТ:ИНН, '; в форме ', $s/Страхователь/УТ:ИНН),
								'',
								''
							)
				)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="8">
<Описание>'КПП' раздела 1 формы ОДВ-1 и 'КПП', указанный в формах, которые ОДВ-1 сопровождает, должны совпадать</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $oKpp := if (not(local:notExistsOrEmpty($odv/Страхователь/УТ:КПП))) then $odv/Страхователь/УТ:КПП else ''
					for $s in $szv
						let $sKpp := if (not(local:notExistsOrEmpty($s/Страхователь/УТ:КПП))) then $s/Страхователь/УТ:КПП else ''
						return if ($sKpp = $oKpp) then ()
						else
							local:result(
								local:nodePosition(if (not(local:notExistsOrEmpty($s/Страхователь/УТ:КПП))) then $s/Страхователь/УТ:КПП else $s/Страхователь),
								concat('В ОДВ-1: ', $oKpp, '; в форме ', $sKpp),
								'',
								''
							)
				)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="9">
<Описание>'Наименование (краткое)' раздела 1 формы ОДВ-1 и 'Наименование (краткое)', указанное в формах, которые ОДВ-1 сопровождает, должны совпадать</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $s in $szv
						let $oName := if (not(local:notExistsOrEmpty($odv/Страхователь/ИС:Наименование))) then $odv/Страхователь/ИС:Наименование else ''
						let $sName := if (not(local:notExistsOrEmpty($s/Страхователь/ИС:Наименование))) then $s/Страхователь/ИС:Наименование else ''
						return if ($oName = $sName) then ()
						else
							local:result(
								local:nodePosition(if (not(local:notExistsOrEmpty($s/Страхователь/ИС:Наименование))) then $s/Страхователь/ИС:Наименование else $s/Страхователь),
								concat('В ОДВ-1: ', $oName, '; в форме ', $sName),
								'',
								''
							)
				)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="10">
<Описание>'Код отчетного периода' раздела 2 формы ОДВ-1 и 'Код отчетного периода', указанный в формах, которые ОДВ-1 сопровождает, должны совпадать</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $odvReportCode := normalize-space($odv/ОтчетныйПериод/Код)
					for $s in $szv						
						return if (normalize-space($s/ОтчетныйПериод/Код) = $odvReportCode) then ()
						else
							local:result(
								local:nodePosition($s/ОтчетныйПериод/Код),
								concat('В ОДВ-1: ', $odv/ОтчетныйПериод/Код, '; в форме ', $s/ОтчетныйПериод/Код),
								'',
								''
							)
				)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="11">
<Описание>'Год отчетного периода' раздела 2 формы ОДВ-1 и 'Год отчетного периода', указанный в формах, которые ОДВ-1 сопровождает, должны совпадать</Описание>
<РезультатЗапроса>
{
local:getResult(
					let $odvReportYear := normalize-space($odv/ОтчетныйПериод/Год)
					for $s in $szv
						return if (normalize-space($s/ОтчетныйПериод/Год) = $odvReportYear) then ()
						else local:result(
								local:nodePosition($s/ОтчетныйПериод/Год),
								concat('В ОДВ-1: ', $odv/ОтчетныйПериод/Год, '; в форме ', $s/ОтчетныйПериод/Год),
								'',
								''
							)
				)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
</БлокПроверок>

