declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $anketa:=$root/ПачкаВходящихДокументов/ЗАЯВЛЕНИЕ_О_ДУБЛИКАТЕ;
declare variable $address:=$anketa//ИзменившиесяДанные/АдресРегистрации;
declare variable $packDoc:=$root/ПачкаВходящихДокументов;
declare variable $snArray:=$root/ПачкаВходящихДокументов/ЗАЯВЛЕНИЕ_О_ДУБЛИКАТЕ//СтраховойНомер;
declare variable $innArray:=$root//ИНН;
declare variable $kppArray:=$root//КПП;
declare variable $pathToFIOContainer:='ФИОизСтрахового';
declare variable $pathToSnilsContainer:='СтраховойНомер';
declare function local:nodeIndex($nodes as node()*, $nodeToFind as node()) as xs:integer
{
for $seq in (1 to count($nodes)) return $seq[$nodes[$seq] is $nodeToFind]
};
declare function local:nodePosition($node as node()?) as node()
{

				element {xs:QName("Результат")} {
					string-join(
						for $ancestor in $node/ancestor-or-self::*
						let $sibsOfSameName := $ancestor/preceding-sibling::*[name() = name($ancestor)]
						let $followingSibling := $ancestor/following-sibling::*[name() = name($ancestor)]
						return
							concat(
								name($ancestor),
								if (count($sibsOfSameName) = 0 and count($followingSibling) = 0)
								then ''
								else concat('[', count($sibsOfSameName) + 1, ']')
					), '/')
				}
};
declare function local:replacePathWithPrefixes($path as xs:string?, $namespaces as xs:string*, $prefixes as xs:string*) as xs:string?
{
if (count($namespaces) > 0) then local:replacePathWithPrefixes( replace($path, local:escape-for-regex($namespaces[1]), if (local:all-whitespace($prefixes[1])) then '' else concat($prefixes[1], ':')), $namespaces[position() > 1], $prefixes[position() > 1]) else $path
};
declare function local:escape-for-regex($arg as xs:string?) as xs:string
{
replace($arg, '(\.|\[|\]|\\|\||\-|\^|\$|\?|\*|\+|\{|\}|\(|\))','\\$1')
};
declare function local:result($path as xs:string, $expected as xs:anyAtomicType, $objectName as xs:string, $objectValue as xs:anyAtomicType) as node()
{
if ($path = '0') then element {xs:QName("Результат")} { $path } else element {xs:QName("Результат")} { element {xs:QName("ПутьДоЭлемента")} { $path }, element {xs:QName("ОжидаемоеЗначение")} { $expected }, element {xs:QName("Объект")} { element {xs:QName("Наименование")} { $objectName }, element {xs:QName("Значение")} { $objectValue } } }
};
declare function local:chars($arg as xs:string?) as xs:string*
{
for $ch in string-to-codepoints($arg) return codepoints-to-string($ch)
};
declare function local:leaf-elements($root as node()?) as element()*
{
$root/descendant-or-self::*[not(*)]
};
declare function local:trim($str as xs:string?) as xs:string
{
replace(replace($str,'\s+$',''),'^\s+','')
};
declare function local:all-whitespace($arg as xs:string?) as xs:boolean
{
normalize-space($arg) = ''
};
declare function local:left-trim($str as xs:string?) as xs:string
{
replace($str,'^\s+','')
};
declare function local:string-ends-with($arg1 as xs:string, $arg2 as xs:string) as xs:boolean
{
substring($arg1, string-length($arg1) - string-length($arg2) + 1) = $arg2
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
declare function local:isEmpty($element) as xs:boolean
{
local:all-whitespace(string($element))
};
declare function local:notExistsOrEmpty($element) as xs:boolean
{

				not(exists($element)) or local:isEmpty($element)
			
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
declare function local:getFIO($fio) as xs:string
{

				concat($fio/Фамилия, ' ', $fio/Имя, if (local:isEmpty($fio/Отчество)) then '' else concat(' ', $fio/Отчество))
			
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
declare function local:dynamic-path($parent as node(), $path as xs:string) as item()*
{

				let $nextStep := local:substring-before-if-contains($path, '/')
				let $restOfSteps := substring-after($path, '/')
				for $child in ($parent/*[local:name-test(name(), $nextStep)], $parent/@*[local:name-test(name(), substring-after($nextStep, '@'))])
				return if ($restOfSteps) then local:dynamic-path($child, $restOfSteps)
				else $child
			
};
declare function local:get-path($parent as node(), $path as xs:string) as item()*
{

				if ($parent = $root) then $root/ИмяФайла
				else 
				let $resultPath := local:dynamic-path($parent, $path)
				return if (normalize-space(string($resultPath)) = '') then local:get-path($parent/parent::*, $path)
				else $resultPath
			
};
<БлокПроверок ID="ВСЗЛ.ОП.1" name="Общие для всех документов правила проверки">
<Проверка ID="1">
<Описание>Значение элемента Номер в пачке равно: если 'Окружение' = 'В составе файла', то от 1 до 201; если 'Окружение' = 'Единичный запрос', то 0; если 'Тип документа' = 'ВХОДЯЩАЯ_ОПИСЬ', то 1</Описание>
<РезультатЗапроса>
{
local:getResult(if (exists($packDoc)) then let $env := data($packDoc/@Окружение) for $num in $packDoc//НомерВпачке return if ($env = 'В составе файла') then if (number($num) >= 1 and number($num) <= 201) then () else local:nodePosition($num) (:else if ($env = 'Единичный запрос') then if (number($num) = 0) then () else local:nodePosition($num):) else if (local-name($packDoc) = 'ВХОДЯЩАЯ_ОПИСЬ') then if (number($num) = 1) then () else local:nodePosition($num) else () else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Последние 2 цифры Страхового номера должны быть числом, подсчитанным по Алгоритму формирования контрольного числа Страхового номера</Описание>
<РезультатЗапроса>
{
local:getResult(if (count($snArray) > 0) then 
					for $item in $snArray 
					return if (translate($item,'0- ','') = '') then let $fio := local:get-path($item/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($item/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($item),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					) 
					else 
					let $sn := translate($item,'- ','')
					return if (xs:integer(substring($sn,1,9)) > 1001998) then 
					let $cs := xs:integer(substring($sn,10)) 
					let $seqSn := local:chars(substring($sn,1,9)) 
					let $cnt := count($seqSn) 
					let $summ := sum( 
					for $i in 1 to $cnt 
					return ($cnt + 1 - $i) * xs:integer($seqSn[$i])) 
					return if ($summ < 100) then 
					if ($cs = $summ) then () else let $fio := local:get-path($item/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($item/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($item),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					) 
					else if ($summ = (100, 101)) then 
					if ($cs = 0) then () else let $fio := local:get-path($item/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($item/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($item),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					) 
					else 
					let $rest := $summ mod 101 
					return if ($rest < 100) then 
					if ($cs = $rest) then () else let $fio := local:get-path($item/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($item/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($item),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					) 
					else if ($cs = 0) then () else let $fio := local:get-path($item/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($item/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($item),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					) 
					else ()
					else ()
					)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>Значение элемента ИНН не должно состоять из одних нулей</Описание>
<РезультатЗапроса>
{
local:getResult(if (count($innArray) > 0) then for $item in $innArray return if (translate($item,'0','') = '') then local:nodePosition($item) else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>Значение элемента КПП должно быть ненулевым</Описание>
<РезультатЗапроса>
{
local:getResult(if (count($kppArray) > 0) then for $item in $kppArray return if (translate($item,'0','') = '') then local:nodePosition($item) else () else ())}
</РезультатЗапроса>
<КодРезультата>10</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>Контрольные цифры ИНН должны быть числом, подсчитанным по Алгоритму формирования контрольного числа ИНН</Описание>
<РезультатЗапроса>
{
local:getResult(if (count($innArray) > 0) then for $inn in $innArray return if (string-length($inn) = 12 and substring($inn,11) != '--') then let $n1 := xs:integer(substring($inn,11,1)) let $n2 := xs:integer(substring($inn,12,1)) let $koef1 := (7,2,4,10,3,5,9,4,6,8) let $koef2 := (3,7,2,4,10,3,5,9,4,6,8) let $inn10 := local:chars(substring($inn,1,10)) let $inn11 := local:chars(substring($inn,1,11)) let $tmps1 := sum( for $i in 1 to 10 return $koef1[$i] * xs:integer($inn10[$i]) ) mod 11 let $tmps2 := sum( for $i in 1 to 11 return $koef2[$i] * xs:integer($inn11[$i]) ) mod 11 let $s1 := if ($tmps1 > 9) then $tmps1 mod 10 else $tmps1 let $s2 := if ($tmps2 > 9) then $tmps2 mod 10 else $tmps2 return if ($s1 = $n1 and $s2 = $n2) then () else local:nodePosition($inn) else let $n := xs:integer(substring($inn,10,1)) let $koef := (2,4,10,3,5,9,4,6,8) let $inn9 := local:chars(substring($inn,1,9)) let $tmps := sum( for $i in 1 to 9 return $koef[$i] *
				xs:integer($inn9[$i]) ) mod 11 let $s := if ($tmps > 9) then $tmps mod 10 else $tmps return if ($s = $n) then () else local:nodePosition($inn) else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>Все символьные элементы вводятся заглавными буквами</Описание>
<РезультатЗапроса>
{
local:getResult(for $item in local:leaf-elements($root) return if (number($item) != number($item)) then if (matches($item, '^[А-ЯЁA-Z0-9_/ \-–.:№;,"\(\)\\\[\]!#\$%\+\{\}@'']*$')) then ()
					else
					let $fio := local:get-path($item/parent::*, $pathToFIOContainer)
					return if ($fio != $root/ФайлПФР) then
					let $snils := local:get-path($item/parent::*, $pathToSnilsContainer)
					return local:result(
						local:nodePosition($item),
						'',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
					)
					else local:nodePosition($item)
					else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="7">
<Описание>Лидирующие пробелы в символьных элементах не допускаются</Описание>
<РезультатЗапроса>
{
local:getResult(for $item in local:leaf-elements($root) return if (number($item) != number($item)) then if ($item = local:left-trim($item)) then ()
					else
					let $fio := local:get-path($item/parent::*, $pathToFIOContainer)
					return if ($fio != $root/ФайлПФР) then
					let $snils := local:get-path($item/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($item),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else local:nodePosition($item)
					else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="8">
<Описание>Если в символьном элементе использован символ '-', то рядом с этим символом пробелы недопустимы</Описание>
<РезультатЗапроса>
{
local:getResult(for $item in local:leaf-elements($root) return if (number($item) != number($item)) then if (contains($item, ' -') or contains($item, '- ') or contains($item, ' –') or contains($item, '– '))
					then 
					let $fio := local:get-path($item/parent::*, $pathToFIOContainer)
					return if ($fio != $root/ФайлПФР) then
					let $snils := local:get-path($item/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($item),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else local:nodePosition($item)
					else () else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="9">
<Описание>Наличие двух и более пробелов подряд внутри символьных элементов не допускается (только один)</Описание>
<РезультатЗапроса>
{
local:getResult(for $item in local:leaf-elements($root) return if (number($item) != number($item)) then if (contains($item, '  '))
					then 
					let $fio := local:get-path($item/parent::*, $pathToFIOContainer)
					return if ($fio != $root/ФайлПФР) then
					let $snils := local:get-path($item/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($item),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else local:nodePosition($item)
					else () else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="11">
<Описание>В пределах файла блоки документов должны быть упорядочены по элементу Номер в пачке</Описание>
<РезультатЗапроса>
{
local:getResult(let $seq := $root//НомерВпачке return if (count($seq) > 0) then for $num in $seq let $pos := local:nodeIndex($seq, $num) return if ($pos != local:nodeIndex($seq, $seq[last()])) then if (number($num) < number($seq[$pos + 1])) then () else local:nodePosition($seq[$pos + 1]) else () else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="12">
<Описание>В пределах файла не допускаются пропуски номеров в пачке</Описание>
<РезультатЗапроса>
{
local:getResult(let $seq := $root//НомерВпачке return if (count($seq) > 0) then for $num in $seq let $pos := local:nodeIndex($seq, $num) return if ($pos != local:nodeIndex($seq, $seq[last()])) then if ((number($num) + 1) = number($seq[$pos + 1])) then () else local:nodePosition($seq[$pos + 1]) else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="13">
<Описание>Если символьный элемент имеет длину меньше, чем указано в формате, наращивание его заключительными пробелами не требуется</Описание>
<РезультатЗапроса>
{
local:getResult(for $item in local:leaf-elements($root) return if (number($item) != number($item)) then if (local:string-ends-with($item, ' ')) then local:nodePosition($item) else () else ())}
</РезультатЗапроса>
<КодРезультата>10</КодРезультата>
</Проверка>
<Проверка ID="14">
<Описание>Элемент 'СостояниеАдреса' в блоке 'РоссийскийАдрес' не указывается</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $a in $address
					return if (local:notExistsOrEmpty($a/РоссийскийАдрес/СостояниеАдреса)) then ()
					else
					let $fio := local:get-path($a/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($a/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($a/РоссийскийАдрес),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
