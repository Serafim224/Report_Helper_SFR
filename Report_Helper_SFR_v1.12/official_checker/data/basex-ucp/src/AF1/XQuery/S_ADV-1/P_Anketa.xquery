declare default element namespace 'http://schema.pfr.ru';
declare variable $document as document-node() external;
declare variable $root := $document/ФайлПФР;
declare variable $anketa:=$root/ПачкаВходящихДокументов/АНКЕТА_ЗЛ;
declare variable $anketaData:=$anketa//АнкетныеДанные;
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
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
<БлокПроверок ID="ВСЗЛ.АНКЕТА.1" name="Блок проверок унфицированного типа Анкета">
<Проверка ID="1">
<Описание>Элемент 'Гражданство' должен быть заполнен</Описание>
<РезультатЗапроса>
{
local:getResult(for $a in $anketaData return if (not(local:notExistsOrEmpty($a/Гражданство))) then () else local:nodePosition($a))}
</РезультатЗапроса>
<КодРезультата>30</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Элемент 'Телефон' должен быть заполнен</Описание>
<РезультатЗапроса>
{
local:getResult(for $a in $anketaData return if ($a[Телефон]) then () else local:nodePosition($a))}
</РезультатЗапроса>
<КодРезультата>20</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>Элемент 'Адрес фактический' должен быть указан только в случае отличия его от 'Адреса регистрации', а также в случае отсутствия 'Адреса регистрации'</Описание>
<РезультатЗапроса>
{
local:getResult(
					for $a in $anketaData
						return if ($a[АдресФактический] and $a[АдресРегистрации]) then
							let $ar := $a/АдресРегистрации
							let $af := $a/АдресФактический
							return if (($ar[РоссийскийАдрес] and $af[РоссийскийАдрес]) or ($ar[ИностранныйАдрес] and $af[ИностранныйАдрес]) or
								($ar[НеструктурированныйАдрес] and $af[НеструктурированныйАдрес])) then
								let $idxCond := if (($ar[Индекс] and $af[Индекс] and $ar/Индекс = $af/Индекс) or (not($ar[Индекс]) and not($af[Индекс]))) then true() else false()
								return if ($ar[РоссийскийАдрес]) then
									if (
										(($ar/РоссийскийАдрес[Регион] and $af/РоссийскийАдрес[Регион] and $ar/РоссийскийАдрес/Регион/ГеографическоеНазвание = $af/РоссийскийАдрес/Регион/ГеографическоеНазвание) or
											(not($ar/РоссийскийАдрес[Регион]) and not($af/РоссийскийАдрес[Регион]))) and
										(($ar/РоссийскийАдрес[Район] and $af/РоссийскийАдрес[Район] and $ar/РоссийскийАдрес/Район/ГеографическоеНазвание = $af/РоссийскийАдрес/Район/ГеографическоеНазвание) or
											(not($ar/РоссийскийАдрес[Район]) and not($af/РоссийскийАдрес[Район]))) and
										(($ar/РоссийскийАдрес[Город] and $af/РоссийскийАдрес[Город] and $ar/РоссийскийАдрес/Город/ГеографическоеНазвание = $af/РоссийскийАдрес/Город/ГеографическоеНазвание) or
											(not($ar/РоссийскийАдрес[Город]) and not($af/РоссийскийАдрес[Город]))) and
										(($ar/РоссийскийАдрес[НаселенныйПункт] and $af/РоссийскийАдрес[НаселенныйПункт] and
											$ar/РоссийскийАдрес/НаселенныйПункт/ГеографическоеНазвание = $af/РоссийскийАдрес/НаселенныйПункт/ГеографическоеНазвание) or
											(not($ar/РоссийскийАдрес[НаселенныйПункт]) and not($af/РоссийскийАдрес[НаселенныйПункт]))) and
										(($ar/РоссийскийАдрес[Улица] and $af/РоссийскийАдрес[Улица] and $ar/РоссийскийАдрес/Улица/ГеографическоеНазвание = $af/РоссийскийАдрес/Улица/ГеографическоеНазвание) or
											(not($ar/РоссийскийАдрес[Улица]) and not($af/РоссийскийАдрес[Улица]))) and
										(($ar/РоссийскийАдрес[Дом] and $af/РоссийскийАдрес[Дом] and $ar/РоссийскийАдрес/Дом/Номер = $af/РоссийскийАдрес/Дом/Номер) or
											(not($ar/РоссийскийАдрес[Дом]) and not($af/РоссийскийАдрес[Дом]))) and
										(($ar/РоссийскийАдрес[Корпус] and $af/РоссийскийАдрес[Корпус] and $ar/РоссийскийАдрес/Корпус/Номер = $af/РоссийскийАдрес/Корпус/Номер) or
											(not($ar/РоссийскийАдрес[Корпус]) and not($af/РоссийскийАдрес[Корпус]))) and
										(($ar/РоссийскийАдрес[Квартира] and $af/РоссийскийАдрес[Квартира] and $ar/РоссийскийАдрес/Квартира/Номер = $af/РоссийскийАдрес/Квартира/Номер) or
											(not($ar/РоссийскийАдрес[Квартира]) and not($af/РоссийскийАдрес[Квартира])))
									) then local:nodePosition($af)
									else ()
								else if ($ar[ИностранныйАдрес]) then
									if (
										($ar/ИностранныйАдрес/КодСтраны = $af/ИностранныйАдрес/КодСтраны) and
										(($ar/ИностранныйАдрес[НазваниеСтраны] and $af/ИностранныйАдрес[НазваниеСтраны] and $ar/ИностранныйАдрес/НазваниеСтраны = $af/ИностранныйАдрес/НазваниеСтраны) or
											(not($ar/ИностранныйАдрес[НазваниеСтраны]) and not($af/ИностранныйАдрес[НазваниеСтраны]))) and
										($ar/ИностранныйАдрес/Адрес = $af/ИностранныйАдрес/Адрес)
									) then local:nodePosition($af)
									else ()
								else
									if ($idxCond and $ar/НеструктурированныйАдрес/Адрес = $af/НеструктурированныйАдрес/Адрес) then local:nodePosition($af)
									else ()
							else ()
						else ()
				)}
</РезультатЗапроса>
<КодРезультата>10</КодРезультата>
</Проверка>
</БлокПроверок>
