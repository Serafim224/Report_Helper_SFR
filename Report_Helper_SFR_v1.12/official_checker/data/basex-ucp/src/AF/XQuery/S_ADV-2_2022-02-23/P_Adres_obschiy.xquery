declare default element namespace 'http://пф.рф/АДВ-2/2022-02-23';
declare namespace УТ = "http://пф.рф/УТ/2022-07-14";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare variable $anketa:=$root/АДВ-2;
declare variable $address:=$anketa/ИзменившиесяДанные/Данные/(УТ:АдресРегистрации | УТ:АдресФактический);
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
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
declare function local:existsAndNotEmpty($element) as xs:boolean
{

				exists($element) and not(local:isEmpty($element))
			
};
<БлокПроверок ID="ВСЗЛ.АДРЕС.1" name="Адрес общий">
<Проверка ID="2">
<Описание>Должен присутствовать хотя бы один из блоков 'Дом', 'Корпус', 'Квартира' блока 'Российский адрес'</Описание>
<РезультатЗапроса>
{
local:getResult(
					if (count($address) > 0) then
						for $a in $address
							return if (not($a[УТ:Иностранный]) and not($a[УТ:Неструктурированный])) then
								if (not(local:notExistsOrEmpty($a/УТ:Дом)) or not(local:notExistsOrEmpty($a/УТ:Корпус)) or not(local:notExistsOrEmpty($a/УТ:Квартира))) then ()
								else local:result(local:nodePosition($a),'','','')
							else ()
					else ()
				)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>В элементах Адреса допустимы только следующие символы и их сочетания: буквы русского алфавита, арабские цифры, буквы латинского алфавита, знаки """, "-", ",", ".", "/", "(", ")"</Описание>
<РезультатЗапроса>
{
local:getResult(
				if (count($address) > 0) then
					for $a in $address
						for $c in $a/descendant::*[not(*)]
							return if (matches($c, '^[a-zA-Zа-яА-ЯёЁ0-9 "\-,\./\(\)]*$')) then ()
							else local:result(local:nodePosition($c),'','','')
				else ()
				)}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>Элемент 'Название страны' должен быть заполнен при значении Тип = 'ИНОСТРАННЫЙ'</Описание>
<РезультатЗапроса>
{

					local:getResult(
						if (count($address/УТ:Иностранный) > 0) then
							for $a in $address/УТ:Иностранный
								let $countryName := $a/УТ:НазваниеСтраны
								return
									if (local:existsAndNotEmpty($countryName)) then ()
									else					
										if (exists($countryName)) then
											local:result(local:nodePosition($countryName), 'Элемент "Название страны" должен быть заполнен', '', '')
										else
											local:result('', 'Отсутствует элемент "Название страны"', '', '')
						else
							()
					)
				}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
</БлокПроверок>

