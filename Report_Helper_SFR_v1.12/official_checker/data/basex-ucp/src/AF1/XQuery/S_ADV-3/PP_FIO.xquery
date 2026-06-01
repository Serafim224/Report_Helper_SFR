declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $anketa:=$root/ПачкаВходящихДокументов/ЗАЯВЛЕНИЕ_О_ДУБЛИКАТЕ;
declare variable $fio:=$anketa//ФИОизСтрахового;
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
declare function local:isRomanDigit($arg as xs:string) as xs:boolean
{
matches($arg, '^(M{0,3})(D?C{0,3}|C[DM])(L?X{0,3}|X[LC])(V?I{0,3}|I[VX])$')
};
declare function local:string-ends-with($arg1 as xs:string, $arg2 as xs:string) as xs:boolean
{
substring($arg1, string-length($arg1) - string-length($arg2) + 1) = $arg2
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
declare function local:nodeType($element) as xs:integer
{

				let $cond0 := local:isEmpty($element)
				let $cond1 := matches($element, "^[a-zA-Z. ;#%!',~@=\?\^\*\+\{\}\[\]/\\\-\(\)]*$")
				let $cond2 := matches($element, "^[А-Яа-яЁё. ;#%!',~@=\?\^\*\+\{\}\[\]/\\\-\(\)]*$")
				let $seq := tokenize(normalize-space(replace($element, "[А-Яа-яЁё. ;#%!',~@=\?\^\*\+\{\}\[\]/\\\-\(\)]", " ")), '\s')
				let $cond3 := sum(for $i in $seq return if (local:isRomanDigit($i)) then 0 else 1) = 0
				return
					if ($cond0) then 0
					else if ($cond1) then 1
					else if ($cond2 or $cond3) then 2
					else 0
			
};
declare function local:isRomanDigitInWorld($arg as xs:string) as xs:boolean
{

				let $latinsOnly := normalize-space(replace($arg, "[А-Яа-яЁё. ;#%!',~@=\?\^\*\+\{\}\[\]/\\\-\(\)]", " "))
				return
					not(local:all-whitespace($latinsOnly))
					and local:isRomanDigit($latinsOnly)
					and string-length($latinsOnly) != string-length($arg)
			
};
declare function local:getFIO($fio) as xs:string
{

				concat($fio/Фамилия, ' ', $fio/Имя, if (local:isEmpty($fio/Отчество)) then '' else concat(' ', $fio/Отчество))
			
};
<БлокПроверок ID="ВСЗЛ.ФИО.1" name="ФИО">
<Проверка ID="1">
<Описание>Должен быть указан хотя бы один из элементов 'Фамилия' или 'Имя'</Описание>
<РезультатЗапроса>
{
local:getResult(if (count($fio) > 0) then for $f in $fio return if (local:notExistsOrEmpty($f/Фамилия) and local:notExistsOrEmpty($f/Имя)) then
					local:result(local:nodePosition($f),'','СНИЛС, ФИО',concat($f/parent::*/СтраховойНомер, ', ', local:getFIO($f)))
					 else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>Элемент 'Отчество' должен быть заполнен</Описание>
<РезультатЗапроса>
{
local:getResult(if (count($fio) > 0) then for $f in $fio return if (not(local:notExistsOrEmpty($f/Отчество))) then () else
					local:result(local:nodePosition($f),'','СНИЛС, ФИО',concat($f/parent::*/СтраховойНомер, ', ', local:getFIO($f)))
					else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="11">
<Описание>В элементе Фамилия допускается открывающая и закрывающая скобки в следующей последовательности символов: фамилии1 один пробел (фамилия2)</Описание>
<РезультатЗапроса>
{
local:getResult(
					if (count($fio) > 0) then
					for $f in $fio
					return if (not(local:notExistsOrEmpty($f/Фамилия)) and (contains($f/Фамилия, '(') or contains($f/Фамилия, ')'))) then
					if (matches($f/Фамилия, "^([а-яА-ЯёЁ\-']+)(\s)(\([а-яА-ЯёЁ\-']+\))$")) then ()
					else local:result(local:nodePosition($f/Фамилия),'','СНИЛС, ФИО',concat($f/parent::*/СтраховойНомер, ', ', local:getFIO($f)))
					else ()
					else ()
					)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>В элементах 'Фамилия', 'Имя', 'Отчество' знак '-' не может быть последним символом элемента</Описание>
<РезультатЗапроса>
{
local:getResult(if (count($fio) > 0) then for $f in $fio return if (count($f/child::*) > 0) then for $c in $f/child::* return if (local:string-ends-with($c,'-')) then
					local:result(local:nodePosition($c),'','СНИЛС, ФИО',concat($f/parent::*/СтраховойНомер, ', ', local:getFIO($f)))
					else () else () else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>Во всех документах в элементах Фамилия, Имя, Отчество допустимы следующие символы и их сочетания: буквы русского алфавита, в том числе буква Ё, буквы латинского алфавита; знаки: '-' (тире), '(апостроф), ')' (закрывающая скобка), '(' (открывающая скобка), '.' (точка), ',' (запятая)</Описание>
<РезультатЗапроса>
{
local:getResult(if (count($fio) > 0) then for $f in $fio return if (count($f/child::*) > 0) then for $c in $f/child::* return if (matches($c, "^[А-Яа-яЁё.,A-Za-z \-'\(\)]*$")) then () else
					local:result(local:nodePosition($c),'','СНИЛС, ФИО',concat($f/parent::*/СтраховойНомер, ', ', local:getFIO($f)))
					else () else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>Во всех документах в элементах Фамилия, Имя, Отчество, латинские буквы допускаются</Описание>
<РезультатЗапроса>
{
local:getResult(if (count($fio) > 0) then for $f in $fio return if (count($f/child::*) > 0) then for $c in $f/child::* return if (not(local:isEmpty($c)) and matches($c, '[a-zA-Z]+')) then
					local:result(local:nodePosition($c),'','СНИЛС, ФИО',concat($f/parent::*/СтраховойНомер, ', ', local:getFIO($f))) else () else () else ())}
</РезультатЗапроса>
<КодРезультата>10</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>Во всех документах в элементах Фамилия, Имя, Отчество, знаки '–' не могут идти подряд или через пробел</Описание>
<РезультатЗапроса>
{
local:getResult(if (count($fio) > 0) then for $f in $fio return if (count($f/child::*) > 0) then for $c in $f/child::* return if (contains($c, '--') or contains($c, '- -')) then
					local:result(local:nodePosition($c),'','СНИЛС, ФИО',concat($f/parent::*/СтраховойНомер, ', ', local:getFIO($f))) else () else () else ())}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="7">
<Описание>Не допускается смешение в элементах Фамилия, Имя, Отчество букв русского и латинского алфавита, кроме латинских букв, образующих правильные римские числа (т.е. буквы I, V, X, L, C, D в правильных сочетаниях)</Описание>
<РезультатЗапроса>
{
local:getResult(
					if (count($fio) > 0) then
						for $f in $fio
							return
								if (count($f/child::*) > 0) then
									for $c in $f/child::*
										let $cond1 := matches($c, "^[a-zA-Z. ;#%!',~@=\?\^\*\+\{\}\[\]/\\\-\(\)]*$")
										let $cond2 := matches($c, "^[А-Яа-яЁё. ;#%!',~@=\?\^\*\+\{\}\[\]/\\\-\(\)]*$")
										let $seq := tokenize(normalize-space(replace($c, "[А-Яа-яЁё. ;#%!',~@=\?\^\*\+\{\}\[\]/\\\-\(\)]", " ")), '\s')
										let $cond3 := sum(for $i in $seq return if (local:isRomanDigit($i)) then 0 else 1) = 0
										let $seq2 := tokenize(normalize-space($c), '\s')
										let $cond4 := sum(for $i in $seq2 return if (local:isRomanDigitInWorld($i)) then 1 else 0) = 0
										return
											if ($cond1 or $cond2 or ($cond3 and $cond4)) then ()
											else local:result(local:nodePosition($c),'','СНИЛС, ФИО',concat($f/parent::*/СтраховойНомер, ', ', local:getFIO($f)))
								else ()
					else ()
				)}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="8">
<Описание>В элементе 'Фамилия' точка '.' и запятая ',' не допускается</Описание>
<РезультатЗапроса>
{
local:getResult(if (count($fio) > 0) then for $f in $fio return if (contains($f/Фамилия, '.') or contains($f/Фамилия, ',')) then
					local:result(local:nodePosition($f/Фамилия),'','СНИЛС, ФИО',concat($f/parent::*/СтраховойНомер, ', ', local:getFIO($f)))
					else () else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="9">
<Описание>В элементах 'Имя' и 'Отчество' точка '.' и запятая ',' допускается</Описание>
<РезультатЗапроса>
{
local:getResult(if (count($fio) > 0) then 
					for $f in $fio return
					if (not(contains($f/Имя, '.')) and (local:notExistsOrEmpty($f/Отчество) or not(contains($f/Отчество, '.')))) then 
						if (not(contains($f/Имя, ',')) and (local:notExistsOrEmpty($f/Отчество) or not(contains($f/Отчество, ',')))) then ()
							else local:result(local:nodePosition($f),'','СНИЛС, ФИО',concat($f/parent::*/СтраховойНомер, ', ', local:getFIO($f)))
						else local:result(local:nodePosition($f),'','СНИЛС, ФИО',concat($f/parent::*/СтраховойНомер, ', ', local:getFIO($f)))
					else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="10">
<Описание>Во всех документах в элементах Фамилия, Имя, Отчество, знак "'" допускается</Описание>
<РезультатЗапроса>
{
local:getResult(if (count($fio) > 0) then for $f in $fio return if (count($f/child::*) > 0) then for $c in $f/child::* return if (contains($c, "'")) then
					local:result(local:nodePosition($c),'','СНИЛС, ФИО',concat($f/parent::*/СтраховойНомер, ', ', local:getFIO($f))) else () else () else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="12">
<Описание>Не допускается наличие более одного римского числа в элементах Фамилия, Имя, Отчество</Описание>
<РезультатЗапроса>
{
local:getResult(
					if (count($fio) > 0) then
						for $f in $fio
							return if (count($f/child::*) > 0) then
								for $c in $f/child::*
									let $seq := tokenize(normalize-space(replace($c, "[А-Яа-яЁё. ;#%!',~@=\?\^\*\+\{\}\[\]/\\\-\(\)]", " ")), '\s')
									return if (count($seq) > 0) then
										let $cond := sum(for $i in $seq	return if (local:isRomanDigit($i)) then 1 else 0) <= 1
										return if ($cond) then () else local:result(local:nodePosition($c),'','СНИЛС, ФИО',concat($f/parent::*/СтраховойНомер, ', ', local:getFIO($f)))
									else ()
							else ()
					else ()
				)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="13">
<Описание>Не допускается указывать в качестве значения элемента Фамилия или Имя, или Отчество только римского числа, если в других полях блока ФИО присутствуют русские буквы</Описание>
<РезультатЗапроса>
{
local:getResult(
					if (count($fio) > 0) then 
						for $f in $fio 
							return 
								if (count($f/child::*) > 0) then 
									for $c in $f/child::* 
										let $seq := tokenize(normalize-space($c), '\s') 
										return 
											if (count($seq) > 0) then 
												let $cond := sum(for $i in $seq return if (local:isRomanDigit($i)) then 1 else 0) = count($seq) 
												return 
													if ($cond) then 
														let $cond2 := 
															sum(
																for $c1 in $f/child::*[local-name(.) != local-name($c)] 
																	return 
																		if (matches($c1, "[А-Яа-яЁё]+$")) then 1 else 0
																) = 0 
														return
															if ($cond2) then () 
															else local:result(local:nodePosition($c),'','СНИЛС, ФИО',concat($f/parent::*/СтраховойНомер, ', ', local:getFIO($f)))
													else () 
											else () 
								else () 
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
