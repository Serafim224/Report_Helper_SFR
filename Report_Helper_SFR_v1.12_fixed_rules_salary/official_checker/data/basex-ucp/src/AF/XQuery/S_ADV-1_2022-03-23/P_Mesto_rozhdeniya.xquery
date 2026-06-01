declare default element namespace 'http://пф.рф/АДВ-1/2022-03-23';
declare namespace УТ = "http://пф.рф/УТ/2022-07-14";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare variable $anketa:=$root/АДВ-1;
declare variable $placeBirth:=$anketa//УТ:МестоРождения;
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
declare function local:valueInSequence($value as xs:anyAtomicType?, $seq as xs:anyAtomicType*) as xs:boolean
{
$value = $seq
};
declare function local:substring-after-last($arg as xs:string?, $delim as xs:string) as xs:string
{
replace($arg, concat('^.*', local:escape-for-regex($delim)), '')
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
<БлокПроверок ID="ВСЗЛ.МР.1" name="Место рождения">
<Проверка ID="1">
<Описание>Должен быть указан хотя бы один из элементов "Город рождения", "Район рождения", "Регион рождения" и "Страна рождения"</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $pb in $placeBirth
						return if ($pb/УТ:Тип = '1' and local:notExistsOrEmpty($pb/УТ:Город) and local:notExistsOrEmpty($pb/УТ:Район) and local:notExistsOrEmpty($pb/УТ:Регион) and local:notExistsOrEmpty($pb/УТ:Страна))
								then local:result(local:nodePosition($pb),'','','')
								else ()
					)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>В элементе 'Город рождения' не допускается указание типа населенного пункта, для чего проверяется первое слово на совпадение с 'г', 'г.', 'гор', 'гор.', 'город', 'с', 'с.', 'село', 'д', 'д.', 'дер', 'дер.', 'деревня', 'ПГТ', 'пос', 'пос.', 'поселок', 'поселок городского типа', 'с/х', 'совхоз', 'к/х', 'колхоз', 'ст', 'ст.', 'станция', 'станица', 'х-р', 'хутор', 'им', 'им.', 'имени'</Описание>
<РезультатЗапроса>
{

local:getResult(
  let $seq := (
    'Г ', 'Г.', 'г ', 'г.', 'гор ', 'гор.', 'Гор ', 'Гор.', 'ГОР ', 'ГОР.', 'город ', 'Город ', 'ГОРОД ', 'с ', 'с.', 'С ', 'С.', 'СЕЛО ', 'село ', 'Село ', 'д ', 'д.', 'Д ', 'Д.', 'дер ', 'дер. ', 'деревня ', 'Дер ', 'ДЕР ', 'Дер. ', 'ДЕР.', 'ДЕРЕВНЯ ', 'Деревня ', 'пос ', 'пос.', 'Пос ', 'Пос.', 'поселок ', 'колхоз ','Поселок ', 'Колхоз ', 'станция ', 'Ст ', 'Станция ', 'с/х', 'совхоз ', 'им ', 'им.', 'Совхоз ', 'Им ', 'Им.', 'к/х', 'х-р', 'хутор ','Хутор ', 'ст ', 'ст.', 'имени ', 'Имени ', 'ПГТ', 'пгт', 'ПОС ', 'ПОС.', 'ПОСЕЛОК ', 'ПОСЕЛОК ГОРОДСКОГО ТИПА', 'С/Х', 'СОВХОЗ ', 'К/Х', 'КОЛХОЗ ', 'СТ ', 'СТ.', 'Ст.', 'СТАНЦИЯ ', 'СТАНИЦА ', 'Х-Р', 'ХУТОР ', 'ИМ ', 'ИМ.', 'ИМЕНИ '
  )
  for $b in $placeBirth
  where $b/УТ:Тип = '1' and not(local:notExistsOrEmpty($b/УТ:Город))
  return
    for $s in $seq
    where starts-with($b/УТ:Город, $s)
    return
      local:result(local:nodePosition($b/УТ:Город), '', '', '')
)
}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>В элементе 'Район рождения' не допускается слово 'район' для чего первое и последнее слово элемента 'Район рождения' проверяются на совпадение с 'район', 'района', 'р-н', 'р-на', 'р-он', 'р-она', 'рай', 'рай.'</Описание>
<РезультатЗапроса>
{

local:getResult(
  let $seq := ('РАЙОН', 'РАЙОНА', 'Р-Н', 'Р-НА', 'Р-ОН', 'Р-ОНА', 'РАЙ ', 'РАЙ.')
  for $b in $placeBirth
  where $b/УТ:Тип = '1' and not(local:notExistsOrEmpty($b/УТ:Район))
  return
    for $s in $seq
    where starts-with($b/УТ:Район, $s) or ends-with($b/УТ:Район, $s)
    return
      local:result(local:nodePosition($b/УТ:Район), '', '', '')
)
}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>Элемент 'Район рождения' должен оканчиваться на 'й'</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $b in $placeBirth
  where $b/УТ:Тип = '1' and not(local:notExistsOrEmpty($b/УТ:Район)) and not(ends-with(upper-case($b/УТ:Район),'Й'))
  return
    local:result(local:nodePosition($b/УТ:Район), '', '', '')
)
}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>Элемент 'Регион рождения' должен быть указан, если указан элемент 'Район рождения'</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $b in $placeBirth
  where $b/УТ:Тип = '1' and not(local:notExistsOrEmpty($b/УТ:Район)) and local:notExistsOrEmpty($b/УТ:Регион)
  return
    local:result(local:nodePosition($b/УТ:Район), '', '', '')
)
}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>В наименовании элемента 'Регион рождения' должно присутствовать одно из перечисленных слов: 'область', 'край', 'АССР', 'ССР', 'АО', 'республика'</Описание>
<РезультатЗапроса>
{

local:getResult(
  let $seq := ('ОБЛАСТЬ', 'КРАЙ', 'АССР', 'ССР', 'АО', 'РЕСПУБЛИКА')
  for $b in $placeBirth
  where $b/УТ:Тип = '1' and not(local:notExistsOrEmpty($b/УТ:Регион))
  return
    let $equals := for $s in $seq where contains(upper-case($b/УТ:Регион), $s) return $s
    where count($equals) <= 0
    return
      local:result(local:nodePosition($b/УТ:Регион), '', '', '')
)
}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="8">
<Описание>В элементах Места рождения с типом 'СТАНДАРТНОЕ' допустимы только следующие символы и их сочетания: буквы русского алфавита, латинские буквы, арабские цифры, знаки '-', '(', ')'</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $b in $placeBirth
  where $b/УТ:Тип = '1'
  return
    for $e in $b/*[not(name()='УТ:Тип')]
    where matches($e, '[^а-яА-ЯёЁ\-\(\)a-zA-Z0-9\s]')
    return
      local:result(local:nodePosition($e), '', '', '')
)
}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="9">
<Описание>В элементах Места рождения с типом 'ОСОБОЕ' допустимы только следующие символы и их сочетания: буквы русского алфавита, латинские буквы, арабские цифры, знаки '-', '/', '(', ')'</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $b in $placeBirth
  where $b/УТ:Тип = '2'
  return
    for $e in $b/*[not(name()='УТ:Тип')]
    where matches($e, '[^/\sа-яА-ЯёЁ\-\(\)a-zA-Z0-9]')
    return
      local:result(local:nodePosition($e), '', '', '')
)
}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="10">
<Описание>Знак '-' не может быть последним символом элемента</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $b in $placeBirth
  return
    for $e in $b/*[not(name()='УТ:Тип')]
    where matches($e, '\-$')
    return
      local:result(local:nodePosition($e), '', '', '')
)
}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="11">
<Описание>Знаки '-' не могут идти подряд или через пробел</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $b in $placeBirth
  return
    for $e in $b/*[not(name()='УТ:Тип')]
    where matches($e, '\-{2}|\-\s+\-')
    return
      local:result(local:nodePosition($e), '', '', '')
)
}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="12">
<Описание>Не допускается смешение в этих элементах букв русского и латинского алфавита, кроме латинских букв, образующих правильные римские числа (т.е. буквы I, V, X, L, C, D в правильных сочетаниях)</Описание>
<РезультатЗапроса>
{

local:getResult(
  for $b in $placeBirth
  return
    for $e in $b/*[not(name()='УТ:Тип')]
      let $e2 := translate($e, '^M{0,4}(CM|CD|D?C{0,3})(XC|XL|L?X{0,3})(IX|IV|V?I{0,3})$', '')
      where matches($e2, '([a-zA-Z])+') and matches($e2, '([а-яА-ЯёЁ])+')
      return
        local:result(local:nodePosition($e), '', '', '')
)
}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
</БлокПроверок>

