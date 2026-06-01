declare namespace УПП = "http://пф.рф/АФ/УПП/типы";

import module namespace support = 'support' at '../support.xq';

declare variable $document as node()* external;
declare variable $params as map(*) external;

if (empty($document) or empty($params('nsiType'))) then
   let $tmp := support:logError('Документ не является корректным XML (не well-formed)')
   return
        <УПП:БлокПроверок Название="Проверка файла на xml well-formed">
            <УПП:Проверка ID="АФ.КСФ.1.1">
                <УПП:ОписаниеПроверки>{'Данный документ не прошел проверку well-formed: ' || $params('name')}</УПП:ОписаниеПроверки>
                <УПП:КодРезультата>50</УПП:КодРезультата>
                <УПП:Ошибки>
                    <УПП:Ошибка>
                        <УПП:Строка/>
                        <УПП:ПутьДоЭлемента>строка 0 символ 0</УПП:ПутьДоЭлемента>
                    </УПП:Ошибка>
                </УПП:Ошибки>
            </УПП:Проверка>
        </УПП:БлокПроверок>

else ()