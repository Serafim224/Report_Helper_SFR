declare namespace УПП = "http://пф.рф/АФ/УПП/типы";

import module namespace s ='support' at '../support.xq';

declare variable $document as node()* external;
declare variable $params as map(*) external;

let $docFilePath := $params('filePath')

return 
    for $scheme in $params('schemas') return
        let $xsdReport := s:validateXsd($docFilePath,  $scheme)
        return if (not(empty($xsdReport))) then
        <УПП:БлокПроверок Название="Проверка файла на соответствие xsd-схеме">{
            for $check at $pos in $xsdReport return <УПП:Проверка ID="АФ.СХ.1.1">
                <УПП:ОписаниеПроверки>{$check/text/text()}</УПП:ОписаниеПроверки>
                <УПП:КодРезультата>50</УПП:КодРезультата>
                <УПП:Ошибки>
                    <УПП:Ошибка>
                        <УПП:Строка/>
                        <УПП:ПутьДоЭлемента>{$check/line/text()}</УПП:ПутьДоЭлемента>
                    </УПП:Ошибка>
                </УПП:Ошибки>
            </УПП:Проверка>
        }
        </УПП:БлокПроверок> else ()


