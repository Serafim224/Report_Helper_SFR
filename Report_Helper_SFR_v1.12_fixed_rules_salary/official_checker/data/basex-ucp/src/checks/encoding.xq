declare namespace УПП = "http://пф.рф/АФ/УПП/типы";

import module namespace s ='support' at '../support.xq';

declare variable $document as node()* external;
declare variable $params as map(*) external;

let $encodingProblem := s:validateEncoding($params('filePath'), $params('encoding'))

return $encodingProblem !
    <УПП:БлокПроверок Название="Проверка кодировки файла">
        {
            for $check in . return
                <УПП:Проверка ID="ПОПД.КОДИРОВКА.{$check/id/text()}">
                    <УПП:ОписаниеПроверки>{$check/text/text()}</УПП:ОписаниеПроверки>
                    <УПП:КодРезультата>{$check/code/text()}</УПП:КодРезультата>
                    <УПП:Ошибки>
                        <УПП:Ошибка>
                            <УПП:Строка/>
                            <УПП:ПутьДоЭлемента>{$check/line/text()}</УПП:ПутьДоЭлемента>
                        </УПП:Ошибка>
                    </УПП:Ошибки>
                </УПП:Проверка>
        }
    </УПП:БлокПроверок>