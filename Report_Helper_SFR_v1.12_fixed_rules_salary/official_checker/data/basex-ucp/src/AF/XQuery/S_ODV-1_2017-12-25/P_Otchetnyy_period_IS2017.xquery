declare default element namespace 'http://пф.рф/ВС/ОДВ-1/2017-12-25';
declare namespace УТ = "http://пф.рф/УТ/2017-08-21";
declare namespace АФ = "http://пф.рф/АФ/2017-08-21";
declare namespace ВС = "http://пф.рф/ВС/типы/2017-10-23";
declare namespace ИС = "http://пф.рф/ВС/ИС/типы/2017-09-11";
declare namespace РВ = "http://пф.рф/ВС/РВ/типы/2017-12-27";
declare namespace КВАФ = "http://пф.рф/АФ";
declare variable $document as document-node() external;
declare variable $root := $document/ЭДПФР;
declare variable $odv:=$root/ОДВ-1;
declare variable $reportPeriod:=$odv/ОтчетныйПериод;
declare function local:nodePosition($node as node()?) as node()
{

				element {xs:QName("Результат")}
				{
					let $prefixes := ()
					let $prefixes := for $s in in-scope-prefixes($root) return insert-before($prefixes, 1, $s)
					let $ns := ()
					let $ns := for $p in $prefixes return insert-before($ns, 1, concat('Q{', namespace-uri-for-prefix($p, $root), '}'))
					return local:replacePathWithPrefixes(path($node), $ns, $prefixes)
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
declare function local:all-whitespace($arg as xs:string?) as xs:boolean
{

				normalize-space($arg) = ''
			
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
declare function local:getResult($res as item()*) as item()*
{
if (exists($res)) then $res else local:result('0','','','')
};
<БлокПроверок ID="ВС.ОП2017.1" name="Блок проверок унифицированного блока 'Отчетный период' документов ИС2017">
<Проверка ID="1">
<Описание>Если 'Год отчетного периода' - 1996, значение в поле 'Код отчетного периода' должно быть 0, 3 или 4</Описание>
<РезультатЗапроса>
{
local:getResult(
					if (count($reportPeriod) > 0) then
						for $rp in $reportPeriod
							return if ($rp/Год = 1996) then
								if ($rp/Код = (0, 3, 4)) then ()
								else local:result(
										local:nodePosition($rp),
										concat('"Код отчетного периода" должен быть 0, 3 или 4; в документе ', $rp/Код),
										'',
										''
									)
							else ()
					else ()
				)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="2">
<Описание>Если 'Год отчетного периода' находится в интервале [1997, 2000], значение в поле 'Код отчетного периода' должно принимать значение 0, 2 или 4</Описание>
<РезультатЗапроса>
{
local:getResult(
					if (count($reportPeriod) > 0) then
						for $rp in $reportPeriod
							return if ($rp/Год >= 1997 and $rp/Год <= 2000) then
								if ($rp/Код = (0, 2, 4)) then ()
								else local:result(
										local:nodePosition($rp),
										concat('"Код отчетного периода" должен быть 0, 2 или 4; в документе ', $rp/Код),
										'',
										''
									)
							else ()
					else ()
				)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="3">
<Описание>Если 'Год отчетного периода' равен 2001, значение в поле 'Код отчетного периода' должно быть 0, 1, 2, 3, 4, 5, 6, 7, 8 или 9 </Описание>
<РезультатЗапроса>
{
local:getResult(
					if (count($reportPeriod) > 0) then
						for $rp in $reportPeriod
							return if ($rp/Год = 2001) then
								if ($rp/Код = (0, 1, 2, 3, 4, 5, 6, 7, 8, 9)) then ()
								else local:result(
										local:nodePosition($rp),
										concat('"Код отчетного периода" должен быть 0, 1, 2, 3, 4, 5, 6, 7, 8 или 9; в документе ', $rp/Код),
										'',
										''
									)
							else ()
					else ()
				)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="4">
<Описание>Если 'Год отчетного периода' находится в интервале [2002, 2009], значение в поле 'Код отчетного периода' должно быть 0</Описание>
<РезультатЗапроса>
{
local:getResult(
					if (count($reportPeriod) > 0) then
						for $rp in $reportPeriod
							return if ($rp/Год >= 2002 and $rp/Год <= 2009) then
								if ($rp/Код = 0) then ()
								else local:result(
										local:nodePosition($rp),
										concat('"Код отчетного периода" должен быть 0; в документе ', $rp/Код),
										'',
										''
									)
							else ()
					else ()
				)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="5">
<Описание>Если 'Год отчетного периода' - 2010, значение в поле 'Код отчетного периода' должно быть 1 или 2</Описание>
<РезультатЗапроса>
{
local:getResult(
					if (count($reportPeriod) > 0) then
						for $rp in $reportPeriod
							return if ($rp/Год = 2010) then
								if ($rp/Код = (1, 2)) then ()
								else local:result(
										local:nodePosition($rp),
										concat('"Код отчетного периода" должен быть 1 или 2; в документе ', $rp/Код),
										'',
										''
									)
							else ()
					else ()
				)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="6">
<Описание>Если 'Год отчетного периода' находится в интервале [2011, 2013], значение в поле 'Код отчетного периода' должно быть 1, 2, 3, 4</Описание>
<РезультатЗапроса>
{
local:getResult(
					if (count($reportPeriod) > 0) then
						for $rp in $reportPeriod
							return if ($rp/Год >= 2011 and $rp/Год <= 2013) then
								if ($rp/Код = (1, 2, 3, 4)) then ()
								else local:result(
										local:nodePosition($rp),
										concat('"Код отчетного периода" должен быть 1, 2, 3 или 4; в документе ', $rp/Код),
										'',
										''
									)
							else ()
					else ()
				)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="7">
<Описание>Если 'Год отчетного периода' находится в интервале [2014, 2016], значение в поле 'Код отчетного периода' должно быть 3, 6, 9 или 0</Описание>
<РезультатЗапроса>
{
local:getResult(
					if (count($reportPeriod) > 0) then
						for $rp in $reportPeriod
							return if ($rp/Год >= 2014 and $rp/Год <= 2016) then
								if ($rp/Код = (0, 3, 6, 9)) then ()
								else local:result(
										local:nodePosition($rp),
										concat('"Код отчетного периода" должен быть 3, 6, 9 или 0; в документе ', $rp/Код),
										'',
										''
									)
							else ()
					else ()
				)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
<Проверка ID="8">
<Описание>Если 'Год отчетного периода' 2017 или больше, значение в поле 'Код отчетного периода' должно быть 0</Описание>
<РезультатЗапроса>
{
local:getResult(
					if (count($reportPeriod) > 0) then
						for $rp in $reportPeriod
							return if ($rp/Год >= 2017) then
								if ($rp/Код = 0) then ()
								else local:result(
										local:nodePosition($rp),
										concat('"Код отчетного периода" должен быть 0; в документе ', $rp/Код),
										'',
										''
									)
							else ()
					else ()
				)}
</РезультатЗапроса>
<КодРезультата>50</КодРезультата>
</Проверка>
</БлокПроверок>

