declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $inputList:=$root/ПачкаВходящихДокументов/ВХОДЯЩАЯ_ОПИСЬ;
declare variable $anketa:=$root/ПачкаВходящихДокументов/ЗАЯВЛЕНИЕ_О_ДУБЛИКАТЕ;
declare variable $address:=$anketa//ИзменившиесяДанные/АдресФактический;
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
declare function local:leaf-elements($root as node()?) as element()*
{
$root/descendant-or-self::*[not(*)]
};
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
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

				let $resultPath := local:dynamic-path($parent, $path)
				return if (normalize-space(string($resultPath)) = '') then local:get-path($parent/parent::*, $path)
				else $resultPath
			
};
<БлокПроверок ID="ВСЗЛ.АДРЕС-Ф.1" name="Адрес общий">
<Проверка ID="1">
<Описание>Элемент 'Индекс' должен быть заполнен для типа адреса 'РОССИЙСКИЙ'</Описание>
<РезультатЗапроса>
{
local:getResult(for $a in $address return if ($a/ТипАдреса = 'РОССИЙСКИЙ') then if (local:notExistsOrEmpty($a/Индекс)) then 
					let $fio := local:get-path($a/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($a/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($a),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Должен присутствовать хотя бы один из блоков 'Дом', 'Корпус', 'Квартира' блока 'Российский адрес'</Описание>
<РезультатЗапроса>
{
local:getResult(for $a in $address return if ($a/ТипАдреса = 'РОССИЙСКИЙ') then if (not(local:notExistsOrEmpty($a/РоссийскийАдрес/Дом)) or not(local:notExistsOrEmpty($a/РоссийскийАдрес/Корпус)) or not(local:notExistsOrEmpty($a/РоссийскийАдрес/Квартира))) then () else 
					let $fio := local:get-path($a/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($a/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($a),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>В элементах Адреса допустимы только следующие символы и их сочетания: буквы русского алфавита, арабские цифры, буквы латинского алфавита, знаки "-", ",", ".", "/", "(", ")"</Описание>
<РезультатЗапроса>
{
local:getResult(for $a in $address for $c in local:leaf-elements($a) return if (matches($c, '^[a-zA-Zа-яА-ЯёЁ0-9 \-,\./\(\)]*$')) then () else 
					let $fio := local:get-path($a/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($a/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($c),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					)}
</РезультатЗапроса>
<КодРезультата>40</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>Значение элемента 'Тип адреса', равное 'НЕСТРУКТУРИРОВАННЫЙ' может быть указано только при значении элемента 'Тип документа' блока 'Входящая опись', равном 'СВЕДЕНИЯ_О_СМЕРТИ'. В остальных случаях указание значения 'НЕСТРУКТУРИРОВАННЫЙ' запрещено</Описание>
<РезультатЗапроса>
{
local:getResult(for $a in $address return if (not(local:notExistsOrEmpty($a/ТипАдреса)) and $a/ТипАдреса = 'НЕСТРУКТУРИРОВАННЫЙ') then if ($inputList/СоставДокументов/НаличиеДокументов/ТипДокумента = 'СВЕДЕНИЯ_О_СМЕРТИ') then () else 
					let $fio := local:get-path($a/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($a/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($a),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>Элемент 'Название страны' должен быть заполнен при Типа адреса = 'ИНОСТРАННЫЙ'</Описание>
<РезультатЗапроса>
{
local:getResult(for $a in $address return if (not(local:notExistsOrEmpty($a/ТипАдреса)) and $a/ТипАдреса = 'ИНОСТРАННЫЙ') then if (not(local:notExistsOrEmpty($a/ИностранныйАдрес/НазваниеСтраны))) then () else 
					let $fio := local:get-path($a/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($a/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($a),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>при значении Типа адреса = 'ИНОСТРАННЫЙ' используется блок Иностранный адрес</Описание>
<РезультатЗапроса>
{
local:getResult(for $a in $address return if ($a/ТипАдреса = 'ИНОСТРАННЫЙ') then if (local:notExistsOrEmpty($a/ИностранныйАдрес)) then 
					let $fio := local:get-path($a/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($a/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($a/ТипАдреса),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="7">
<Описание>при значении Типа адреса = 'НЕСТРУКТУРИРОВАННЫЙ' используется блок Неструктурированный адрес</Описание>
<РезультатЗапроса>
{
local:getResult(for $a in $address return if ($a/ТипАдреса = 'НЕСТРУКТУРИРОВАННЫЙ') then if (local:notExistsOrEmpty($a/НеструктурированныйАдрес)) then 
					let $fio := local:get-path($a/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($a/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($a/ТипАдреса),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="8">
<Описание>при значении Типа адреса = 'РОССИЙСКИЙ' используется блок Российский адрес</Описание>
<РезультатЗапроса>
{
local:getResult(for $a in $address return if ($a/ТипАдреса = 'РОССИЙСКИЙ') then if (local:notExistsOrEmpty($a/РоссийскийАдрес)) then 
					let $fio := local:get-path($a/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($a/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($a/ТипАдреса),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="9">
<Описание>При значении Типа адреса, отличного от 'РОССИЙСКИЙ', индекс рекомендуется к заполнению</Описание>
<РезультатЗапроса>
{
local:getResult(for $a in $address return if ($a/ТипАдреса != 'РОССИЙСКИЙ') then if (local:notExistsOrEmpty($a/Индекс)) then 
					let $fio := local:get-path($a/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($a/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($a/ТипАдреса),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else () else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
</БлокПроверок>
