declare default element namespace 'http://пф.рф/ВС/СЗВ-М/2017-01-01';
declare namespace УТ = "http://пф.рф/унифицированныеТипы/2014-01-01";
declare namespace АФ = "http://пф.рф/АФ";
declare namespace АФ3 = "http://пф.рф/АФ/2017-01-01";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare variable $szv:=$root/СЗВ-М;
declare variable $innArray:=$root/СЗВ-М/СписокЗЛ//ИНН;
declare variable $snArray:=$root/СЗВ-М/СписокЗЛ/ЗЛ/СНИЛС;
declare variable $dateArray:=$root//ДатаЗаполнения;
declare variable $orgArray:=($root//НаименованиеОрганизации, $root//НаименованиеКраткое);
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
declare function local:chars($arg as xs:string?) as xs:string*
{
for $ch in string-to-codepoints($arg)
				return codepoints-to-string($ch)
};
declare function local:leaf-elements($root as node()?) as element()*
{
$root/descendant-or-self::*[not(*)]
};
declare function local:trim($str as xs:string?) as xs:string
{
replace(replace($str,'\s+$',''),'^\s+','')
};
declare function local:leftTrim($str as xs:string?) as xs:string
{
replace($str,'^\s+','')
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
declare function local:isEmpty($element) as xs:boolean
{
local:all-whitespace(string($element))
};
declare function local:getFIO($fio) as xs:string
{

				concat($fio/УТ:Фамилия, ' ', $fio/УТ:Имя, if (local:isEmpty($fio/УТ:Отчество)) then '' else concat(' ', $fio/УТ:Отчество))
			
};
<БлокПроверок ID="ВСЗЛ.ОП.1" name="Общие для всех документов правила проверки">
<Проверка ID="1">
<Описание>Последние 2 цифры Страхового номера должны быть числом, подсчитанным по Алгоритму формирования контрольного числа Страхового номера</Описание>
<РезультатЗапроса>
{
local:getResult(if (count($snArray) > 0) then
					for $item in $snArray
						let $sn := translate($item,'- ','')
						return if (xs:integer(substring($sn,1,9)) > 1001998) then
							let $cs := xs:integer(substring($sn,10))
							let $seqSn := local:chars(substring($sn,1,9))
							let $cnt := count($seqSn)
							let $summ := sum(
								for $i in 1 to $cnt
								return ($cnt + 1 - $i) * xs:integer($seqSn[$i]))
							return if ($summ < 100) then
								if ($cs = $summ) then () else local:result(local:nodePosition($item), '', 'СНИЛС', $item)
							else if ($summ = (100, 101)) then
								if ($cs = 0) then () else local:result(local:nodePosition($item), '', 'СНИЛС', $item)
							else
								let $rest := $summ mod 101
								return if ($rest < 100) then
									if ($cs = $rest) then () else local:result(local:nodePosition($item), '', 'СНИЛС', $item)
								else if ($cs = 0) then () else local:result(local:nodePosition($item), '', 'СНИЛС', $item)
							else ()
						else ()
					)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="9">
<Описание>Контрольные цифры ИНН физического лица должны быть числом, подсчитанным по Алгоритму формирования контрольного числа ИНН</Описание>
<РезультатЗапроса>
{
local:getResult(if (count($innArray) > 0) then
					for $inn in $innArray
						return if (string-length($inn) = 12 and substring($inn,11) != '--') then
							let $n1 := xs:integer(substring($inn,11,1))
							let $n2 := xs:integer(substring($inn,12,1))
							let $koef1 := (7,2,4,10,3,5,9,4,6,8)
							let $koef2 := (3,7,2,4,10,3,5,9,4,6,8)
							let $inn10 := local:chars(substring($inn,1,10))
							let $inn11 := local:chars(substring($inn,1,11))
							let $tmps1 := sum(
								for $i in 1 to 10
								return $koef1[$i] * xs:integer($inn10[$i])
							) mod 11
							let $tmps2 := sum(
								for $i in 1 to 11
								return $koef2[$i] * xs:integer($inn11[$i])
							) mod 11
							let $s1 := if ($tmps1 > 9) then $tmps1 mod 10 else $tmps1
							let $s2 := if ($tmps2 > 9) then $tmps2 mod 10 else $tmps2
							return if ($s1 = $n1 and $s2 = $n2) then () else local:result(local:nodePosition($inn),'','','')
						else
							let $n := xs:integer(substring($inn,10,1))
							let $koef := (2,4,10,3,5,9,4,6,8)
							let $inn9 := local:chars(substring($inn,1,9))
							let $tmps := sum(
								for $i in 1 to 9
								return $koef[$i] * xs:integer($inn9[$i])
							) mod 11
							let $s := if ($tmps > 9) then $tmps mod 10 else $tmps
							return if ($s = $n) then () else local:result(local:nodePosition($inn),'','','')
				else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="10">
<Описание>У элементов, являющихся датой, год должен быть целым числом, состоящим из 4-х цифр</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $a in $dateArray
					return if (matches($a, '^\d{4}-.*')) 
						then ()
						else local:result(local:nodePosition($a),concat('Дата ', $a, ' некорректна'),'','')
					)
				}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="11">
<Описание>Наименование организации не может быть пустым</Описание>
<РезультатЗапроса>
{
local:getResult(
						if (count($orgArray) > 0) then
							for $o in $orgArray
								return if (local:isEmpty($o)) 
									then local:result(local:nodePosition($o),'','','')
									else ()
						else ()
					)
				}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
</БлокПроверок>

