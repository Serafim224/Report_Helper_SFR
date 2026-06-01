declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $info:=$root/ПачкаВходящихДокументов/КОНВЕРТАЦИЯ/СтажДоРегистрации/ПериодДеятельности;
declare variable $outs:=$root//ОсобыеУсловияТруда;
declare variable $pathToFIOContainer:='ФИО';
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
declare function local:ddmmyyyy-to-date($dateString as xs:string?) as xs:date?
{
if (empty($dateString)) then () else if (not(matches($dateString,'^\D*(\d{2})\D*(\d{2})\D*(\d{4})\D*$'))) then () else xs:date(replace($dateString,'^\D*(\d{2})\D*(\d{2})\D*(\d{4})\D*$','$3-$2-$1'))
};
declare function local:valueInSequence($value as xs:anyAtomicType?, $seq as xs:anyAtomicType*) as xs:boolean
{
$value = $seq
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
<БлокПроверок ID="ВСЗЛ.ОУТ.1" name="Блок проверок Особые условия труда">
<Проверка ID="1">
<Описание>Если хотя бы один из элементов 'Дата начала периода' и 'Дата конца периода' блока 'Основная строка' является датой, меньшей 01.01.1992, то в элементе 'ОснованиеОУТ' не может быть указано значений ЗП12А и ЗП12Б</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $is in $info
						for $stg in $is/ВсеПериодыРаботы/ПериодРаботы
							let $db := $stg/ОсновнаяСтрока/ДатаНачалаПериода
							let $de := $stg/ОсновнаяСтрока/ДатаКонцаПериода
						return if (not(local:notExistsOrEmpty($stg/ОсновнаяСтрока/ОсобенностиУчета/ОсобыеУсловияТруда/ОснованиеОУТ)))
									then if (local:ddmmyyyy-to-date($db) < xs:date('1992-01-01') or local:ddmmyyyy-to-date($de) < xs:date('1992-01-01'))
											then if (local:valueInSequence($stg/ОсновнаяСтрока/ОсобенностиУчета/ОсобыеУсловияТруда/ОснованиеОУТ, ('ЗП12А', 'ЗП12Б')))
													then 
													let $fio := local:get-path($stg/parent::*, $pathToFIOContainer)
													let $snils := local:get-path($stg/parent::*, $pathToSnilsContainer)
													return local:result(
														local:nodePosition($stg/ОсновнаяСтрока/ОсобенностиУчета/ОсобыеУсловияТруда/ОснованиеОУТ),
														'',
														'СНИЛС, ФИО',
														concat($snils, ', ', local:getFIO($fio))
														)
													else ()
											else ()
									else ())
				}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Блок 'Особые условия труда' не может быть пустым: если отсутствуют элементы 'Основание ОУТ' и 'Позиция списка' весь блок должен отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(for $out in $outs return if (count($out/child::*) > 0) then ()
					else 
					let $fio := local:get-path($out/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($out/parent::*, $pathToSnilsContainer)
					return local:result(
						local:nodePosition($out),
						'',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
						)
					)}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>Если элемент 'Основание ОУТ' имеет значение '27-1' или 'ЗП12А', элемент 'Позиция списка' должен быть указан и начинаться с '1'</Описание>
<РезультатЗапроса>
{
local:getResult(for $out in $outs return if (not(local:notExistsOrEmpty($out/ОснованиеОУТ)) and $out/ОснованиеОУТ = ('27-1','ЗП12А')) then if (not(local:notExistsOrEmpty($out/ПозицияСписка)) and starts-with($out/ПозицияСписка, '1')) then ()
					else
					let $fio := local:get-path($out/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($out/parent::*, $pathToSnilsContainer)
					return local:result(
						local:nodePosition($out),
						'',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>Если элемент 'Основание ОУТ' имеет значение '27-2' или 'ЗП12Б', элемент 'Позиция списка' должен быть указан и начинаться с '2', '1010300Б', '1010100Г' или с '1010100Д'</Описание>
<РезультатЗапроса>
{
local:getResult(for $out in $outs return if (not(local:notExistsOrEmpty($out/ОснованиеОУТ)) and $out/ОснованиеОУТ = ('27-2','ЗП12Б')) then if (not(local:notExistsOrEmpty($out/ПозицияСписка)) and (starts-with($out/ПозицияСписка, '2') or starts-with($out/ПозицияСписка, '1010300Б') or starts-with($out/ПозицияСписка, '1010100Г') or starts-with($out/ПозицияСписка, '1010100Д'))) then ()
					else
					let $fio := local:get-path($out/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($out/parent::*, $pathToSnilsContainer)
					return local:result(
						local:nodePosition($out),
						'',
						'СНИЛС, ФИО',
						concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>При значении 'Основания ОУТ' отличном от '27-1', 'ЗП12А', '27-2' или 'ЗП12Б' элемент 'Позиция списка' должен отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(for $out in $outs return if (not(local:notExistsOrEmpty($out/ОснованиеОУТ)) and not($out/ОснованиеОУТ = ('27-1', '27-2', 'ЗП12А', 'ЗП12Б'))) then if (local:notExistsOrEmpty($out/ПозицияСписка)) then ()
					else
					let $fio := local:get-path($out/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($out/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($out/ПозицияСписка),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
