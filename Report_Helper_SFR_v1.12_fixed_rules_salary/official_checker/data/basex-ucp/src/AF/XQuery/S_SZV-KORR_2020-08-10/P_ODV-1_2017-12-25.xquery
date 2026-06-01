declare default element namespace 'http://пф.рф/СЗВ-КОРР/2020-08-10';
declare namespace УТ = "http://пф.рф/УТ/2017-08-21";
declare namespace АФ = "http://пф.рф/АФ/2017-08-21";
declare namespace ВС = "http://пф.рф/ВС/типы/2017-10-23";
declare namespace ИС = "http://пф.рф/ВС/ИС/2020-08-10";
declare namespace РВ = "http://пф.рф/ВС/РВ/типы/2017-12-27";
declare namespace КВАФ = "http://пф.рф/АФ";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare variable $odv:=$root/ОДВ-1;
declare variable $szv:=$root/СЗВ-КОРР;
declare variable $pathToFIOContainer:='ЗЛ/ФИО';
declare variable $pathToSnilsContainer:='ЗЛ/СНИЛС';
declare function local:nodeIndex($nodes as node()*, $nodeToFind as node()) as xs:integer
{

				for $seq in (1 to count($nodes))
				return $seq[$nodes[$seq] is $nodeToFind]
			
};
declare function local:nodePosition($node as node()?) as node()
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
declare function local:substring-before-if-contains($arg as xs:string?, $delim as xs:string) as xs:string?
{

				if (contains($arg, $delim)) then substring-before($arg, $delim)
				else $arg
			
};
declare function local:substring-after-if-contains($arg as xs:string?, $delim as xs:string) as xs:string?
{

				if (contains($arg, $delim)) then substring-after($arg, $delim)
				else $arg
			
};
declare function local:name-test($testname as xs:string?, $names as xs:string*) as xs:boolean
{

				$testname = $names
				or
				$names = '*'
				or
				local:substring-after-if-contains($testname, ':') = (for $name in $names return substring-after($name, '*:'))
				or
				substring-before($testname, ':') = (for $name in $names[contains(., ':*')] return substring-before($name,':*'))
			
};
declare function local:dynamic-path($parent as node(), $path as xs:string) as item()*
{

				let $nextStep := local:substring-before-if-contains($path, '/')
				let $restOfSteps := substring-after($path, '/')
				for $child in ($parent/*[local:name-test(name(), $nextStep)], $parent/@*[local:name-test(name(), substring-after($nextStep, '@'))])
				return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
				else $child
			
};
declare function local:getFIO($fio) as xs:string
{

				concat($fio/УТ:Фамилия, ' ', $fio/УТ:Имя, if (local:isEmpty($fio/УТ:Отчество)) then '' else concat(' ', $fio/УТ:Отчество))
			
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
<БлокПроверок ID="ВС.ОДВ-1_2017-12-25.1" name="Блок проверок документа Форма ОДВ-1 для формата от 2017-12-25">
<Проверка ID="1">
<Описание>Каждый указанный в разделе 5 формы ОДВ-1 код особых условий труда в сочетании с кодом позиции списка или код выслуги лет должен присутствовать в формах СЗВ-СТАЖ с типом 'Исходная', СЗВ-ИСХ и СЗВ-КОРР с типом 'Особая', сопровождаемых ОДВ-1</Описание>
<РезультатЗапроса>
{
local:getResult(
					if ($root/СЗВ-СТАЖ/Тип = '0' or exists($root/СЗВ-ИСХ) or (exists($root/СЗВ-КОРР) and count($root/СЗВ-КОРР) = count($root/СЗВ-КОРР[Тип = '2']))) then

						let $odv_codesOUT := $odv/ОснованияДНП/Основание/ОУТ/Код

						return if (count($odv_codesOUT) > 0) then
							let $codesOUTWithPos := ()
							let $codesOUTWithPos := for $c in $szv/СтажевыйПериод//ИС:ОУТ[ИС:ПозицияСписка]/ИС:Код return insert-before($codesOUTWithPos, 1, string-join(($c,fn:upper-case($c/../ИС:ПозицияСписка)),'|'))

							let $codesOUT_VL :=	$szv/СтажевыйПериод//ИС:ОУТ[not(ИС:ПозицияСписка)]/ИС:Код | $szv/СтажевыйПериод//ИС:ВЛ/ИС:Основание

							for $c in $odv_codesOUT
								return
								if (exists($c/../ПозицияСписка)) then
									if (string-join(($c,fn:upper-case($c/../ПозицияСписка)),'|') = $codesOUTWithPos) then ()
									else local:result(local:nodePosition($c),concat('Отсутствует в сведениях, но указано в ОДВ-1: ',$c,', ',$c/../ПозицияСписка),'','')
								else
									if ($c = $codesOUT_VL) then ()
									else local:result(local:nodePosition($c),concat('Отсутствует в сведениях, но указано в ОДВ-1: ',$c),'','')
						else ()
					else ()
				)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
</БлокПроверок>

