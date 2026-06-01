xquery version "3.1";
module namespace local = "format";

declare namespace УПП = "http://пф.рф/АФ/УПП/типы";

declare namespace УТ="http://пф.рф/унифицированныеТипы/2014-01-01";

declare namespace АФ="http://пф.рф/АФ";

import module namespace v ='var' at '../var.xq';
import module namespace impl = 'format-impl' at '../ucp-format-impl.xq';
(:
TODO передать работу с УПП на mutable node
:)

declare function local:protocol-header($resultMaps as map(*)*,
        $generatorApplicationName as xs:string,
        $processingStartDate as xs:string,
        $processingEndDate as xs:string,
        $curDate as xs:string,
        $guid as xs:string
)  as node()
{
    let $formCode := fn:fold-right( $resultMaps ! .( 'typeName' ), (), function( $result, $curr ) { if ( empty( $curr ) ) then $result else $result || '/' || $curr  } )

    let $header :=
        <ЭДПФР xmlns="http://пф.рф/АФ/УПП/Общий/2016-03-15/2016-03-15">
            <УПП>
                <УПП:ПроверяемыйДокумент КодФормы="{$formCode}">
                    {$resultMaps ! .('name') ! <УПП:Файл ИмяФайла="{.}"/>}
                </УПП:ПроверяемыйДокумент>
                <УПП:ПроверочныйМодуль ДатаВремяНачала="{$processingStartDate}" ДатаВремяОкончания="{$processingEndDate}" Наименование="{$generatorApplicationName}">
                    <УПП:ПроверкаФайлов>
                        {for $result in $resultMaps return
                            let $all-results := $result('checks') ! map:for-each(., function($k, $v){$v('protocol')})
                            return
                                <УПП:Файл ИмяФайла="{$result('name')}">
                                    {if (not(empty(filter($all-results, function($x) {not(empty($x))})))) then
                                        <УПП:Результат>{$all-results}</УПП:Результат>
                                    else ''}
                                </УПП:Файл>
                        }
                    </УПП:ПроверкаФайлов>
                </УПП:ПроверочныйМодуль>
            </УПП>
            {
                impl:service-info($guid, $curDate, $resultMaps)
            }
        </ЭДПФР>

    return $header
};

declare function local:flk-ucp-map($protocol as node()*, $afVer as xs:string*)  as node()* {
    switch($afVer)

        case '1' return local:flk-ucp-map-1($protocol)

        case '3' return local:flk-ucp-map-3($protocol)

        default return local:flk-ucp-map-2($protocol)

};

(:
TODO передать работу с УПП на mutable node
:)
declare function local:flk-ucp-map-1($protocol as node()*)  as node()* {
    local:flk-ucp-rec-map-1($protocol/@ID, $protocol)
};

declare function local:flk-ucp-rec-map-1($checkBlockID as xs:string, $checkBlock as node()*)  as node()* {
    $checkBlock !
    <УПП:БлокПроверок Название="{./@name}">
        { for $block in ./*:БлокПроверок   return local:flk-ucp-rec-map-1(concat($checkBlockID,'.', $block/@ID), $block)}
        { for $check in ./*:Проверка   return
            <УПП:Проверка ID="{concat($checkBlockID,'.',$check/@ID)}">
                <УПП:ОписаниеПроверки>{$check/*:Описание/text()}</УПП:ОписаниеПроверки>
                {
                    let $errors := for $error in $check/*:РезультатЗапроса/*:Результат where not (not (empty($error/text())) and $error/text() = '0') return $error

                    return if (not(empty($errors))) then (
                        <УПП:КодРезультата>{$check/*:КодРезультата/text()}</УПП:КодРезультата>,
                        <УПП:Ошибки>{ for $errorItem in $errors return
                            <УПП:Ошибка>
                                <УПП:Строка/>
                                {
                                    if (not(empty($errorItem/*:ПутьДоЭлемента)))
                                        then <УПП:ПутьДоЭлемента>{$errorItem/*:ПутьДоЭлемента/text()}</УПП:ПутьДоЭлемента>
                                        else <УПП:ПутьДоЭлемента>{replace($errorItem, 'FLC/body', '')}</УПП:ПутьДоЭлемента>
                                }
                                {
                                    if (not(empty($errorItem/*:ОжидаемоеЗначение))) then (

                                        $errorItem/*:ОжидаемоеЗначение ! <УПП:ОжидаемоеЗначение>{./text()}</УПП:ОжидаемоеЗначение>,
                                        let $obj := $errorItem/*:Объект
                                        return $obj !
                                        <УПП:Объект>
                                            <УПП:Наименование>{./*:Наименование/text()}</УПП:Наименование>
                                            <УПП:Значение>{./*:Значение/text()}</УПП:Значение>
                                        </УПП:Объект>
                                    ) else ''
                                }
                            </УПП:Ошибка>
                        }</УПП:Ошибки>)
                    else
                        <УПП:КодРезультата>00</УПП:КодРезультата>
                }
            </УПП:Проверка>}
    </УПП:БлокПроверок>
};

declare function local:flk-ucp-map-2($protocol as node()*)  as node()* {
    local:flk-ucp-rec-map-2($protocol/@ID, $protocol)
};

declare function local:flk-ucp-rec-map-2($checkBlockID as xs:string, $checkBlock as node()*)  as node()* {
    $checkBlock !
    <УПП:БлокПроверок Название="{./@name}">
        { for $block in ./*:БлокПроверок   return local:flk-ucp-rec-map-2(concat($checkBlockID,'.', $block/@ID), $block)}
        { for $check in ./*:Проверка   return
            <УПП:Проверка ID="{concat($checkBlockID,'.',$check/@ID)}">
                <УПП:ОписаниеПроверки>{$check/*:Описание/text()}</УПП:ОписаниеПроверки>
                {
                    let $errors := for $error in $check/*:РезультатЗапроса/*:Результат where not (not (empty($error/text())) and $error/text() = '0') return $error

                    return if (not(empty($errors))) then (
                        <УПП:КодРезультата>{$check/*:КодРезультата/text()}</УПП:КодРезультата>,
                        <УПП:Ошибки>{ for $errorItem in $errors return
                            <УПП:Ошибка>
                                <УПП:Строка/>
                                <УПП:ПутьДоЭлемента>{$errorItem/*:ПутьДоЭлемента/text()}</УПП:ПутьДоЭлемента>
                                {
                                    $errorItem/*:ОжидаемоеЗначение ! <УПП:ОжидаемоеЗначение>{./text()}</УПП:ОжидаемоеЗначение>,
                                    let $obj := $errorItem/*:Объект
                                    return $obj !
                                    <УПП:Объект>
                                        <УПП:Наименование>{./*:Наименование/text()}</УПП:Наименование>
                                        <УПП:Значение>{./*:Значение/text()}</УПП:Значение>
                                    </УПП:Объект>
                                }
                            </УПП:Ошибка>
                        }</УПП:Ошибки>)
                    else
                        <УПП:КодРезультата>00</УПП:КодРезультата>
                }
            </УПП:Проверка>}
    </УПП:БлокПроверок>
};

declare function local:flk-ucp-map-3($protocol as node()*)  as node()* {
    local:flk-ucp-rec-map-3($protocol/@ID, $protocol)
};

declare function local:flk-ucp-rec-map-3($checkBlockID as xs:string, $checkBlock as node()*)  as node()* {
    $checkBlock !
    <УПП:БлокПроверок Название="{./@name}">
        { for $block in ./*:БлокПроверок   return local:flk-ucp-rec-map-1(concat($checkBlockID,'.', $block/@ID), $block)}
        { for $check in ./*:Проверка   return
            <УПП:Проверка ID="{concat($checkBlockID,'.',$check/@ID)}">
                <УПП:ОписаниеПроверки>{$check/*:Описание/text()}</УПП:ОписаниеПроверки>
                {
                    let $errors := for $error in tokenize($check/*:РезультатЗапроса,'\s') where $error != '0' return $error

                    return if (not(empty($errors))) then (
                        <УПП:КодРезультата>{$check/*:КодРезультата/text()}</УПП:КодРезультата>,
                        <УПП:Ошибки>{ for $errorItem in $errors return
                            <УПП:Ошибка>
                                <УПП:Строка/>
                                <УПП:ПутьДоЭлемента>{replace($errorItem,'FLC/body','')}</УПП:ПутьДоЭлемента>
                            </УПП:Ошибка>
                        }</УПП:Ошибки>)
                    else
                        <УПП:КодРезультата>00</УПП:КодРезультата>
                }
            </УПП:Проверка>}
    </УПП:БлокПроверок>
};

declare function local:check-error($nodeXPath as xs:string,
        $expectedValue as xs:string?,
        $actualValue as xs:string,
        $name as xs:string?) as node()+ {


    <УПП:Ошибка>
        <УПП:Строка/>
        <УПП:ПутьДоЭлемента>{$nodeXPath}</УПП:ПутьДоЭлемента>
        {$expectedValue ! <УПП:ОжидаемоеЗначение>{$expectedValue}</УПП:ОжидаемоеЗначение>}
        <УПП:Объект>
            {$name ! <УПП:Наименование>{.}</УПП:Наименование>}
            <УПП:Значение>{$actualValue}</УПП:Значение>
        </УПП:Объект>
    </УПП:Ошибка>
};

declare function local:check-error($nodeXPath as xs:string,
        $expectedValue as xs:string?,
        $actualValue as xs:string) as node()+ {
    local:check-error($nodeXPath, $expectedValue, $actualValue, ())
};

declare function local:ucp-check($checkId as xs:string,
        $checkDesc as xs:string,
        $resultCode,
        $errors as item()*
) as node()+ {

    <УПП:Проверка ID="{$checkId}">
        <УПП:ОписаниеПроверки>{$checkDesc}</УПП:ОписаниеПроверки>
        {if (not(empty($errors))) then (
            <УПП:КодРезультата>{$resultCode}</УПП:КодРезультата>,
            <УПП:Ошибки>{$errors}</УПП:Ошибки>
        ) else
            <УПП:КодРезультата>00</УПП:КодРезультата>
        }
    </УПП:Проверка>
};

declare function local:check-ok($checkId as xs:string,
        $checkDesc as xs:string) as node()+ {
    <Проверка ID="{$checkId}">
        <ОписаниеПроверки>{$checkDesc}</ОписаниеПроверки>
        <КодРезультата>00</КодРезультата>
    </Проверка>
};