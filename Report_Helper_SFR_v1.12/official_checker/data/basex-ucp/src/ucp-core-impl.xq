xquery version "3.0";
module namespace local = "core-impl";

import module namespace core ='core' at 'lib/ucp-core.xq';
import module namespace v ='var' at 'var.xq';
import module namespace support = 'support' at 'support.xq';

declare function local:doc-checks($xml as document-node()*, $params as map(*), $docConf as map(*))  as map(*) {
  
  let $wellFormedResult := core:doc-check('well-formed', $xml, map:put($params, 'nsiType', $docConf('nsiType')), $docConf)
  let $result := 
    if ($wellFormedResult('status') = $v:criticalStatusId) then map{'well-formed' : $wellFormedResult} else

            let $tmp := support:logInfo('Тип документа: ' || $docConf('afCode'))
            let $tmp := support:logInfo('Формирование протокола:')
            let $tmp := support:logInfo('Имя файла документа: ' || $params('name'))
            let $tmp := support:logInfo('Проверка соответствия документа схеме XSD:')

      let $schemasToBooleanMap := $docConf('xsd')
      let $schemas := fn:filter(map:keys($schemasToBooleanMap), $schemasToBooleanMap) ! ($v:afDir || .)
      
            let $tmp := support:logInfo('Схема XSD: ' || string-join($schemas, ', '))
      
      let $xsdResult := core:doc-check('xsd-check', $xml, map:put($params, 'schemas', $schemas), $docConf)
      let $xsdError := $xsdResult('status') = $v:criticalStatusId
      
      let $tmp := if ($xsdError) then support:logInfo('ФЛК проверки не выполняются, т.к. нашлись ошибки xsd')
                                 else support:logInfo('Формат документа соответствует схеме')
                                 
      let $tmp := support:logInfo('Проверка соответствия формату имени файла')  
      
      let $params := map:put($params, 'regNum', $params('regNumFunction')($xml, $docConf('afCode')))
        
      let $fileNameResult := core:doc-check('filename', $xml, map:merge(($params, map{'docTypeName': $docConf('afCode'), 'afType': $docConf('afType')})), $docConf)
      let $encoding := if (empty($docConf('encoding'))) then 'utf-8' else $docConf('encoding')
      let $encodingResult := core:doc-check('encoding', $xml, map:put($params, 'encoding', $encoding), $docConf)
      return if ($xsdError) then 
                   map{'well-formed' : $wellFormedResult, 'xsd' : $xsdResult, 'file-name': $fileNameResult, 'encoding': $encodingResult} 
             else   
                   let $flkResult := core:doc-check('flk', $xml, $params, $docConf)
                   return if ($flkResult('status') = $v:criticalStatusId) then map{'well-formed' : $wellFormedResult, 'xsd' : $xsdResult, 'file-name': $fileNameResult, 'encoding': $encodingResult, 'flk': $flkResult} else
                   let $fpResult := core:doc-check('fp', $xml, $params, $docConf)
      
      return map{'well-formed' : $wellFormedResult, 'xsd' : $xsdResult, 'file-name': $fileNameResult, 'encoding': $encodingResult, 'flk': $flkResult, 'fp': $fpResult}
  
  return $result  
};

