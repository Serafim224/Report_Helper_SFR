declare default element namespace 'http://пф.рф/АДВ-3/2022-03-23';
declare namespace УТ = "http://пф.рф/УТ/2022-07-14";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare function local:nodeIndex($nodes as node()*, $nodeToFind as node()) as xs:integer
{
for $seq in (1 to count($nodes))
				return $seq[$nodes[$seq] is $nodeToFind]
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
let $anketa:=$root/АДВ-3
let $snArray:=$anketa//УТ:СНИЛС
return local:getResult(if (count($snArray) > 0) then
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
<Проверка ID="2">
<Описание>Значение элемента ИНН не должно состоять из одних нулей</Описание>
<РезультатЗапроса>
{
let $anketa:=$root/АДВ-3
let $innArray:=$anketa//ИНН
return local:getResult(if (count($innArray) > 0) then
					for $item in $innArray
						return if (translate($item,'0','') = '') then local:result(local:nodePosition($item),'','','') else ()
				else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>

