declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $fio:=$root/ПачкаВходящихДокументов/КОНВЕРТАЦИЯ/ФИО;
declare variable $info:=$root/ПачкаВходящихДокументов/КОНВЕРТАЦИЯ/СтажДоРегистрации/ПериодДеятельности;
declare variable $regFeatures:=$root//ОсобенностиУчета;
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
<БлокПроверок ID="ВСЗЛ.ОУ.1" name="Блок проверок Особенности учета и Особенности учета (без оценки)">
<Проверка ID="1">
<Описание>Должен быть указан хотя бы один элемент или блок блока 'Особенности учета (без оценки)'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $ou in $regFeatures
						return 
							if (local:isEmpty(string-join(local:leaf-elements($ou))))
							then
								let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
								let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
								return local:result(
									local:nodePosition($ou),
									'',
									'СНИЛС, ФИО',
									concat($snils, ', ', local:getFIO($fio))
								)
							else ()
					)}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Если в блоке 'Исчисляемый стаж (один год)' отсутствует элемент 'Основание ИС' и указан один из блоков 'Выработка в часах' или 'Выработка календарная (один год)', то должен быть указан блок 'Особые условия труда'</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (local:notExistsOrEmpty($ou/ИсчисляемыйСтаж/ОснованиеИС) and (not(local:notExistsOrEmpty($ou/ИсчисляемыйСтаж/ВыработкаВчасах)) or not(local:notExistsOrEmpty($ou/ИсчисляемыйСтаж/ВыработкаКалендарная)))) then if (local:notExistsOrEmpty($ou/ОсобыеУсловияТруда))
					then
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($ou),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>При указании в элементе 'ДекретДети' значения 'ДЕТИ' значение элемента 'Отчество' блока 'ФИО' не должно оканчиваться на '-ич'</Описание>
<РезультатЗапроса>
{
local:getResult(for $i in $info return if (count($i/СтажевыйПериод/ЛьготныйСтаж/ОсобенностиУчета[ДекретДети = 'ДЕТИ']) > 0) then if (not(local:notExistsOrEmpty($i/ФИО/Отчество))) then if (not(ends-with($i/ФИО/Отчество, 'ИЧ'))) then ()
					else
					let $fio := local:get-path($i/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($i/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($i/ФИО/Отчество),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else () else ())}
</РезультатЗапроса>
<КодРезультата>10</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>При указании в элементе 'ДекретДети' значения 'ДЕКРЕТ' значение элемента 'Отчество' блока 'ФИО' не должно оканчиваться на '-ич'</Описание>
<РезультатЗапроса>
{
local:getResult(for $i in $info return if (count($i/СтажевыйПериод/ЛьготныйСтаж/ОсобенностиУчета[ДекретДети = 'ДЕКРЕТ']) > 0) then if (not(local:notExistsOrEmpty($i/ФИО/Отчество))) then if (not(ends-with($i/ФИО/Отчество, 'ИЧ'))) then ()
					else
					let $fio := local:get-path($i/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($i/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($i/ФИО/Отчество),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>Если в блоке 'Территориальные условия' указано значение доли ставки в элементе 'Коэффициент', то в блоке 'Исчисляемый стаж (один год)' должен отсутствовать блок 'Выработка календарная (один год)' (фактически отработанное время)</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (not(local:notExistsOrEmpty($ou/ТерриториальныеУсловия/Коэффициент)) and $ou/ТерриториальныеУсловия/Коэффициент > 0) then if (not(local:notExistsOrEmpty($ou/ИсчисляемыйСтаж/ВыработкаКалендарная)))
					then
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($ou),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else () else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>Для блока Период деятельности блока СЗВ-К: элемент Профессия или должность должен быть указан</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (contains(local:nodePosition($ou), 'КОНВЕРТАЦИЯ')) then if (not(local:notExistsOrEmpty($ou/ПрофессияДолжность))) then ()
					else
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($ou),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="7">
<Описание>Для блока Период деятельности, находящегося не в блоке СЗВ-К: элемент Профессия или должность должен отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (not(contains(local:nodePosition($ou), 'КОНВЕРТАЦИЯ'))) then if (local:notExistsOrEmpty($ou/ПрофессияДолжность)) then ()
					else
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($ou/ПрофессияДолжность),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					 else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="9">
<Описание>Если 'Основание ТУ' имеет значение Ч31, Ч33, Ч34, Ч35, Ч36, элемент 'Коэффициент' должен отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (not(local:notExistsOrEmpty($ou/ТерриториальныеУсловия)) and not(local:notExistsOrEmpty($ou/ТерриториальныеУсловия/ОснованиеТУ)) and $ou/ТерриториальныеУсловия/ОснованиеТУ = ('Ч31','Ч33','Ч34','Ч35','Ч36')) then if (local:notExistsOrEmpty($ou/ТерриториальныеУсловия/Коэффициент)) then ()
					else
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($ou/ТерриториальныеУсловия/Коэффициент),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="11">
<Описание>Если 'Основание ОУТ' равно '27-1' или 'ЗП12А' и 'Позиция списка' имеет значение 12100000-11465, должно быть указано 'Основание ИС' ВОДОЛАЗ и указан блок 'Выработка в часах'</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (not(local:notExistsOrEmpty($ou/ОсобыеУсловияТруда)) and not(local:notExistsOrEmpty($ou/ОсобыеУсловияТруда/ОснованиеОУТ)) and not(local:notExistsOrEmpty($ou/ОсобыеУсловияТруда/ПозицияСписка)) and ($ou/ОсобыеУсловияТруда/ОснованиеОУТ = ('27-1','ЗП12А')) and ($ou/ОсобыеУсловияТруда/ПозицияСписка = '12100000-11465')) then if (not(local:notExistsOrEmpty($ou/ИсчисляемыйСтаж)) and not(local:notExistsOrEmpty($ou/ИсчисляемыйСтаж/ОснованиеИС)) and ($ou/ИсчисляемыйСтаж/ОснованиеИС = 'ВОДОЛАЗ') and not(local:notExistsOrEmpty($ou/ИсчисляемыйСтаж/ВыработкаВчасах))) then ()
					else
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($ou),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="12">
<Описание>Если указано 'Основание ИС' ВОДОЛАЗ , то 'Позиция списка' должна иметь значение 12100000-11465</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (not(local:notExistsOrEmpty($ou/ИсчисляемыйСтаж)) and not(local:notExistsOrEmpty($ou/ИсчисляемыйСтаж/ОснованиеИС)) and ($ou/ИсчисляемыйСтаж/ОснованиеИС = 'ВОДОЛАЗ')) then if (not(local:notExistsOrEmpty($ou/ОсобыеУсловияТруда)) and not(local:notExistsOrEmpty($ou/ОсобыеУсловияТруда/ПозицияСписка)) and ($ou/ОсобыеУсловияТруда/ПозицияСписка = '12100000-11465')) then ()
					else
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($ou),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="13">
<Описание>Если 'Позиция списка' имеет значение 12003000-17541, то 'Основание ОУТ' должно быть равно '27-1' или 'ЗП12А', а 'Основание ВЛ' должно быть равно 27-14 или УВД</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (not(local:notExistsOrEmpty($ou/ОсобыеУсловияТруда)) and not(local:notExistsOrEmpty($ou/ОсобыеУсловияТруда/ПозицияСписка)) and ($ou/ОсобыеУсловияТруда/ПозицияСписка = '12003000-17541')) then if (not(local:notExistsOrEmpty($ou/ОсобыеУсловияТруда/ОснованиеОУТ)) and ($ou/ОсобыеУсловияТруда/ОснованиеОУТ = ('27-1','ЗП12А')) and not(local:notExistsOrEmpty($ou/ВыслугаЛет)) and not(local:notExistsOrEmpty($ou/ВыслугаЛет/ОснованиеВЛ)) and ($ou/ВыслугаЛет/ОснованиеВЛ = ('27-14','УВД'))) then ()
					else
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($ou),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="14">
<Описание>Если указано 'Основание ОУТ' и 'Доля ставки' в блоке 'Выслуга лет', а элемент 'Декрет-дети' отсутствует, то 'Основание ВЛ' должно быть указано, в блоке Исчисляемый стаж блок 'Выработка календарная' должен присутствовать, а блок 'Выработка в часах' - отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (not(local:notExistsOrEmpty($ou/ОсобыеУсловияТруда)) and not(local:notExistsOrEmpty($ou/ОсобыеУсловияТруда/ОснованиеОУТ)) and not(local:notExistsOrEmpty($ou/ВыслугаЛет)) and not(local:notExistsOrEmpty($ou/ВыслугаЛет/ДоляСтавки)) and local:notExistsOrEmpty($ou/ДекретДети)) then if (not(local:notExistsOrEmpty($ou/ВыслугаЛет/ОснованиеВЛ)) and not(local:notExistsOrEmpty($ou/ИсчисляемыйСтаж/ВыработкаКалендарная)) and local:notExistsOrEmpty($ou/ИсчисляемыйСтаж/ВыработкаВчасах)) then ()
					else
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($ou),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="15">
<Описание>Если элемент 'Декрет-дети' имеет значение ДЕТИ, ДЛДЕТИ, АДМИНИСТР, КВАЛИФ, ОБЩЕСТ, СДКРОВ, ОТСТРАН, ПРОСТОЙ, ЧАЭС, ДОПВЫХ, ДЕТИПРЛ или НЕОПЛ, блоки 'Особые условия труда', 'Исчисляемый стаж' и 'Выслуга лет' должны отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (not(local:notExistsOrEmpty($ou/ДекретДети)) and $ou/ДекретДети = ('ДЕТИ', 'ДЛДЕТИ', 'АДМИНИСТР', 'КВАЛИФ', 'ОБЩЕСТ', 'СДКРОВ', 'ОТСТРАН', 'ПРОСТОЙ', 'ДЕТИПРЛ', 'ЧАЭС', 'ДОПВЫХ', 'НЕОПЛ')) then if (local:notExistsOrEmpty($ou/ОсобыеУсловияТруда) and local:notExistsOrEmpty($ou/ИсчисляемыйСтаж) and local:notExistsOrEmpty($ou/ВыслугаЛет)) then ()
					else
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($ou),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="16">
<Описание>Если элемент 'Декрет-дети' имеет значение ДЕКРЕТ, ДЛОТПУСК, ВАХТА, МЕСЯЦ, МЕДНЕТРУД или ВРНЕТРУД, блоки 'Выработка в часах' и 'Выработка календарная' в блоках 'Исчисляемый стаж' и 'Выслуга лет' должны отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (not(local:notExistsOrEmpty($ou/ДекретДети)) and $ou/ДекретДети = ('ДЕКРЕТ', 'ДЛОТПУСК', 'ВАХТА', 'МЕСЯЦ', 'МЕДНЕТРУД', 'ВРНЕТРУД')) then if (local:notExistsOrEmpty($ou/ИсчисляемыйСтаж/ВыработкаКалендарная) and local:notExistsOrEmpty($ou/ИсчисляемыйСтаж/ВыработкаВчасах) and local:notExistsOrEmpty($ou/ВыслугаЛет/ВыработкаКалендарная) and local:notExistsOrEmpty($ou/ВыслугаЛет/ВыработкаВчасах)) then ()
					else
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($ou),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="17">
<Описание>При указании значений МЕСЯЦ или МЕДНЕТРУД в элементе 'Декрет-Дети' требуется обязательное заполнение хотя бы одной из групп реквизитов 'Территориальные условия', 'Особые условия труда', 'Исчисляемый стаж', 'Выслуга лет'</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (not(local:notExistsOrEmpty($ou/ДекретДети)) and $ou/ДекретДети = ('МЕСЯЦ', 'МЕДНЕТРУД')) then if (count($ou/ТерриториальныеУсловия/child::*) > 0 or count($ou/ОсобыеУсловияТруда/child::*) > 0 or count($ou/ИсчисляемыйСтаж/child::*) > 0 or count($ou/ВыслугаЛет/child::*) > 0) then ()
					else 
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($ou),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="18">
<Описание>Если 'Позиция списка' имеет значение 23307000-17541, то 'Основание ТУ' блока 'Территориальные условия' должно принимать значение Ч31, Ч33, Ч34, Ч35 или Ч36</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (not(local:notExistsOrEmpty($ou/ОсобыеУсловияТруда)) and not(local:notExistsOrEmpty($ou/ОсобыеУсловияТруда/ПозицияСписка)) and ($ou/ОсобыеУсловияТруда/ПозицияСписка = '23307000-17541')) then if (not(local:notExistsOrEmpty($ou/ТерриториальныеУсловия)) and not(local:notExistsOrEmpty($ou/ТерриториальныеУсловия/ОснованиеТУ)) and ($ou/ТерриториальныеУсловия/ОснованиеТУ = ('Ч31','Ч33','Ч34','Ч35','Ч36'))) then ()
					else
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($ou),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="19">
<Описание>Если элемент 'Декрет-дети' имеет значение УЧОТПУСК, блоки 'Особые условия труда', 'Исчисляемый стаж' и 'Выслуга лет' должны отсутствовать</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures return if (not(local:notExistsOrEmpty($ou/ДекретДети)) and $ou/ДекретДети = 'УЧОТПУСК') then if (local:notExistsOrEmpty($ou/ОсобыеУсловияТруда) and local:notExistsOrEmpty($ou/ИсчисляемыйСтаж) and local:notExistsOrEmpty($ou/ВыслугаЛет)) then ()
					else
					let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
					let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
					return local:result(
					local:nodePosition($ou),
					'',
					'СНИЛС, ФИО',
					concat($snils, ', ', local:getFIO($fio))
					)
					else ())}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="20">
<Описание>Для периодов работы до 31.12.2001 (включительно) одновременное заполнение блоков 'Особые условия труда' и 'Выслуга лет' допускается только в следующих случаях: - 'Основание ОУТ' равно ЗП12А, 'Позиция списка' равно 1010100а, 'Основание ВЛ' равно ЗП78ВП или ЗП78ГР; - 'Основание ОУТ' равно ЗП12А, 'Позиция списка' равно 1010100б или начинается с 1010100г...,1010100д..., 1010300а..., 1010300б..., 10104000..., 1010600а..., 1010600б... и 'Основание ВЛ' равно ЗП78ГР; - 'Основание ОУТ' равно ЗП12Б, 'Позиция списка' равно 2010100а и 'Основание ВЛ' равно ЗП78ГР; - 'Основание ОУТ' равно ЗП12А, 'Позиция списка' равно 1010100е и 'Основание ВЛ' принимает одно из значений ЗП81ГД, ЗП81СМ, ХИРУРСМ или ХИРУРГД; - 'Основание ОУТ' равно ЗП12А, 'Позиция списка' начинается с 1200200а... и 'Основание ВЛ' равно ЗП78ФЛ; - 'Основание ОУТ' равно ЗП12Б, 'Позиция списка' начинается с 22417010..., 22417020... или 23003010... и 'Основание ВЛ' равно ЗП78ФЛ; - 'Основание ОУТ' равно ЗП12И и
				'Основание ВЛ' равно ЗП78ФЛ; - 'Основание ОУТ' равно ЗП12Б, 'Позиция списка' принимает одно из значений: 2260000а, 2260000в, 2260000г, 2260000д, 2260000е, 2260000ж, 22600000-1754б, 22600000-1754в, 22600000-1754г, 22600000-14467, 22600000-1754а, 'Основание ВЛ' принимает одно из значений ЗП81ГД, ЗП81СМ, ХИРУРСМ или ХИРУРГД; - 'Основание ОУТ' равно ЗП12А, 'Позиция списка' начинается с 12300000... и 'Основание ВЛ' равно ЗП81ГД, ЗП81СМ, ХИРУРСМ или ХИРУРГД; - 'Основание ОУТ' равно ЗП12Б, 'Позиция списка' равна 2260000б или 22600000-1754а и 'Основание ВЛ' равно ЗП81ГД, ЗП81СМ, ХИРУРСМ, ХИРУРГД, ЗП80ПД, ЗП80РК; - 'Основание ОУТ' равно ЗП12Л и 'Основание ВЛ' равно ЗП78СС; - 'Основание ОУТ' равно ЗП12М и 'Основание ВЛ' принимает одно из значений ЗП81ГД, ЗП81СМ, ХИРУРСМ или ХИРУРГД</Описание>
<РезультатЗапроса>
{
local:getResult(for $ou in $regFeatures let $needCheck := local:ddmmyyyy-to-date($ou/parent::*/ДатаКонцаПериода) <= xs:date('2001-12-31') and count($ou/ОсобыеУсловияТруда/child::*) > 0 and count($ou/ВыслугаЛет/child::*) > 0 and not(local:notExistsOrEmpty($ou/ОсобыеУсловияТруда/ОснованиеОУТ)) and not(local:notExistsOrEmpty($ou/ВыслугаЛет/ОснованиеВЛ)) let $cond1 := if (($ou/ОсобыеУсловияТруда/ОснованиеОУТ = 'ЗП12А') and not(local:notExistsOrEmpty($ou/ОсобыеУсловияТруда/ПозицияСписка)) and ($ou/ОсобыеУсловияТруда/ПозицияСписка = '1010100А') and ($ou/ВыслугаЛет/ОснованиеВЛ = ('ЗП78ВП','ЗП78ГР'))) then true() else false() let $cond2 := if (($ou/ОсобыеУсловияТруда/ОснованиеОУТ = 'ЗП12А') and not(local:notExistsOrEmpty($ou/ОсобыеУсловияТруда/ПозицияСписка)) and (($ou/ОсобыеУсловияТруда/ПозицияСписка = '1010100Б') or starts-with($ou/ОсобыеУсловияТруда/ПозицияСписка,'1010100Г') or starts-with($ou/ОсобыеУсловияТруда/ПозицияСписка,'1010100Д') or
				starts-with($ou/ОсобыеУсловияТруда/ПозицияСписка,'1010300А') or starts-with($ou/ОсобыеУсловияТруда/ПозицияСписка,'1010300Б') or starts-with($ou/ОсобыеУсловияТруда/ПозицияСписка,'10104000') or starts-with($ou/ОсобыеУсловияТруда/ПозицияСписка,'1010600А') or starts-with($ou/ОсобыеУсловияТруда/ПозицияСписка,'1010600Б')) and ($ou/ВыслугаЛет/ОснованиеВЛ = 'ЗП78ГР')) then true() else false() let $cond3 := if (($ou/ОсобыеУсловияТруда/ОснованиеОУТ = 'ЗП12Б') and not(local:notExistsOrEmpty($ou/ОсобыеУсловияТруда/ПозицияСписка)) and ($ou/ОсобыеУсловияТруда/ПозицияСписка = '2010100А') and ($ou/ВыслугаЛет/ОснованиеВЛ = 'ЗП78ГР')) then true() else false() let $cond4 := if (($ou/ОсобыеУсловияТруда/ОснованиеОУТ = 'ЗП12А') and not(local:notExistsOrEmpty($ou/ОсобыеУсловияТруда/ПозицияСписка)) and ($ou/ОсобыеУсловияТруда/ПозицияСписка = '1010100Е') and ($ou/ВыслугаЛет/ОснованиеВЛ = ('ЗП81ГД','ЗП81СМ','ХИРУРСМ','ХИРУРГД'))) then true() else false() let $cond5 := if
				(($ou/ОсобыеУсловияТруда/ОснованиеОУТ = 'ЗП12А') and not(local:notExistsOrEmpty($ou/ОсобыеУсловияТруда/ПозицияСписка)) and starts-with($ou/ОсобыеУсловияТруда/ПозицияСписка,'1200200А') and ($ou/ВыслугаЛет/ОснованиеВЛ = 'ЗП78ФЛ')) then true() else false() let $cond6 := if (($ou/ОсобыеУсловияТруда/ОснованиеОУТ = 'ЗП12Б') and not(local:notExistsOrEmpty($ou/ОсобыеУсловияТруда/ПозицияСписка)) and (starts-with($ou/ОсобыеУсловияТруда/ПозицияСписка,'22417010') or starts-with($ou/ОсобыеУсловияТруда/ПозицияСписка,'22417020') or starts-with($ou/ОсобыеУсловияТруда/ПозицияСписка,'23003010')) and ($ou/ВыслугаЛет/ОснованиеВЛ = 'ЗП78ФЛ')) then true() else false() let $cond7 := if (($ou/ОсобыеУсловияТруда/ОснованиеОУТ = 'ЗП12И') and ($ou/ВыслугаЛет/ОснованиеВЛ = 'ЗП78ФЛ')) then true() else false() let $cond8 := if (($ou/ОсобыеУсловияТруда/ОснованиеОУТ = 'ЗП12Б') and not(local:notExistsOrEmpty($ou/ОсобыеУсловияТруда/ПозицияСписка)) and (($ou/ОсобыеУсловияТруда/ПозицияСписка = '2260000А')
				or ($ou/ОсобыеУсловияТруда/ПозицияСписка = '2260000В') or ($ou/ОсобыеУсловияТруда/ПозицияСписка = '2260000Г') or ($ou/ОсобыеУсловияТруда/ПозицияСписка = '2260000Д') or ($ou/ОсобыеУсловияТруда/ПозицияСписка = '2260000Е') or ($ou/ОсобыеУсловияТруда/ПозицияСписка = '2260000Ж') or ($ou/ОсобыеУсловияТруда/ПозицияСписка = '22600000-1754Б') or ($ou/ОсобыеУсловияТруда/ПозицияСписка = '22600000-1754В') or ($ou/ОсобыеУсловияТруда/ПозицияСписка = '22600000-1754Г') or ($ou/ОсобыеУсловияТруда/ПозицияСписка = '22600000-14467') or ($ou/ОсобыеУсловияТруда/ПозицияСписка = '22600000-1754А')) and ($ou/ВыслугаЛет/ОснованиеВЛ = ('ЗП81ГД','ЗП81СМ','ХИРУРСМ ','ХИРУРГД'))) then true() else false() let $cond9 := if (($ou/ОсобыеУсловияТруда/ОснованиеОУТ = 'ЗП12А') and not(local:notExistsOrEmpty($ou/ОсобыеУсловияТруда/ПозицияСписка)) and starts-with($ou/ОсобыеУсловияТруда/ПозицияСписка,'12300000') and ($ou/ВыслугаЛет/ОснованиеВЛ = ('ЗП81ГД','ЗП81СМ','ХИРУРСМ','ХИРУРГД'))) then true() else false()
				let $cond10 := if (($ou/ОсобыеУсловияТруда/ОснованиеОУТ = 'ЗП12Б') and not(local:notExistsOrEmpty($ou/ОсобыеУсловияТруда/ПозицияСписка)) and ($ou/ОсобыеУсловияТруда/ПозицияСписка = '2260000б' or $ou/ОсобыеУсловияТруда/ПозицияСписка = '22600000-1754а') and ($ou/ВыслугаЛет/ОснованиеВЛ = ('ЗП81ГД','ЗП81СМ','ХИРУРСМ','ХИРУРГД','ЗП80ПД','ЗП80РК'))) then true() else false() let $cond11 := if (($ou/ОсобыеУсловияТруда/ОснованиеОУТ = 'ЗП12Л') and ($ou/ВыслугаЛет/ОснованиеВЛ = 'ЗП78СС')) then true() else false() let $cond12 := if (($ou/ОсобыеУсловияТруда/ОснованиеОУТ = 'ЗП12М') and ($ou/ВыслугаЛет/ОснованиеВЛ = ('ЗП81ГД','ЗП81СМ','ХИРУРСМ','ХИРУРГД'))) then true() else false() return if ($needCheck) then if ($cond1 or $cond2 or $cond3 or $cond4 or $cond5 or $cond6 or $cond7 or $cond8 or $cond9 or $cond10 or $cond11 or $cond12) then ()
				else
				let $fio := local:get-path($ou/parent::*, $pathToFIOContainer)
				let $snils := local:get-path($ou/parent::*, $pathToSnilsContainer)
				return local:result(
				local:nodePosition($ou),
				'',
				'СНИЛС, ФИО',
				concat($snils, ', ', local:getFIO($fio))
				)
				else ())}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
</БлокПроверок>
