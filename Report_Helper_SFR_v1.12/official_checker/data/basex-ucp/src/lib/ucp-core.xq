xquery version "3.0";
module namespace local = "core";

import module namespace impl ='core-impl' at '../ucp-core-impl.xq';
import module namespace ucp ='format' at 'ucp-format.xq';
import module namespace docInfo ='docInfo' at 'doc-info.xq';
import module namespace v ='var' at '../var.xq';
import module namespace cr ='cr' at '../config-reader.xq';
import module namespace functx = 'http://www.functx.com';

   (:
	TODO передать работу с УПП на mutable node
	:)
  
declare function local:getXqFileFullNames($docConf as map(*), $xqCode as xs:string) as xs:string* {
    let $xqFilesToBooleanMap := map:merge((map:get($docConf('checks'), $xqCode), map {}))
    let $xqueryFileNames := fn:filter(map:keys($xqFilesToBooleanMap), $xqFilesToBooleanMap)
    return $xqueryFileNames ! ($v:afDir || .)      
};
  
declare function local:check-xquery($checkKey as xs:string, $xml as document-node()*, $params as map(*), $docConf as map(*))  as node()* {

  let $xqueryResult :=
    for $xqueryFileName in (local:getXqFileFullNames($docConf, $checkKey))
      let $protocol := xquery:invoke($xqueryFileName, map{ 'document': $xml, 'dictFile': $docConf('dictFile'), 'params' : $params})
      return local:process-protocol($protocol, $checkKey, $docConf)
  
  return $xqueryResult

};

declare function local:process-protocol($protocol as node()*, $xqCode as xs:string, $docConf as map(*)) as node()* {
  switch($xqCode)
    case 'flk'
      return         
        copy $c := $protocol
        modify (    
          insert node ucp:flk-ucp-map($c, $docConf('afType')) into $c,
          delete node $c/*
        )
        return $c/*
    default return $protocol
};

declare function local:doc-check($checkKey as xs:string, $xml as document-node()*, $params as map(*), $docConf as map(*)*) as map(*) {
  let $protocol := local:check-xquery($checkKey, $xml, $params, $docConf)
  let $status := local:ucp-status-with-conf($protocol, $docConf)
  let $maxErrorCode := fn:max($protocol//*:Проверка/*:КодРезультата/text())
  let $result := map { 'protocol' :  $protocol, 'status' :  $status, 'maxCode' : $maxErrorCode }
  return $result
};

declare function local:doc-meta($xml as document-node()*, $docTypeCode as xs:string*, $checks as map(*), $params as map(*))  as map(*)* {
    
  let $docInfo := docInfo:map-doc($xml, $docTypeCode, $checks, $params) 
 
  return $docInfo
};


declare function local:create-ucp-doc($requestId as xs:string, $docs as map(*)*, $params as map(*)) as map(*) 
{

(:
   let $r := fn:error(xs:QName('err:UCP001'), 'package', serialize($docs[1]('regNum') , map {'method': 'json'} )) 
:)
   
  let $startTime := string(current-dateTime())
  let $cnt := count($docs)
 
  let $resultMap :=  $docs ! ( 
    let $content := .('content') ! ( if(. instance of element()) then document{.} else .)
    let $docConf := cr:type-map($content, .('params')('type'))
    let $params := map:merge(($params, .('params'), map{'afType': $docConf('afType')}), map{'duplicates' : 'reject'})
    let $checks := impl:doc-checks($content, $params, $docConf)
    
    return map { 
          'name'                 : .('params')('name'),  (: doc file name:)
          'type'                 : $docConf('nsiType'), 
          'typeName'             : $docConf('afCode'), (: form code :)
          'checks'               : $checks,
          'meta'                 : local:doc-meta($content, $docConf('nsiType'), $checks, $params),
          'isServiceInfo'        : $cnt < 2 or docInfo:is-service-info(map:get($params, 'packageType'), $docConf('nsiType')),
          'isFillCounteragent'   : docInfo:is-fill-counteragent($content, $docConf('nsiType'))
        }
      )
  
  let $docs := ()
  
  let $endtTime := string(current-dateTime())

  let $ucpDoc := ucp:protocol-header($resultMap, $params('generatorApplicationName'), $startTime, $endtTime, $endtTime, local:format-guid($requestId)) 

  let $ucpStatus := max (( $resultMap ! .('checks') ! max( map:for-each(., function($k, $v) {$v('status')}))))
  
  return map { 'ucp' : $ucpDoc , 'status' : $ucpStatus}
};

declare function local:ucp-status($chekResult as node()*, $checkCriticalCode as xs:integer, $checkWarningCode as xs:integer?)  as xs:integer  (: XML UPP result. Output createUPP :)
{
   
  let $maxErrorCode := fn:max($chekResult//*:Проверка/*:КодРезультата/text())
  
  let $uppStatus := if ($maxErrorCode >= $checkCriticalCode) then $v:criticalStatusId (: Critical UPP status ID :)
                    else if(not(empty($checkWarningCode)) and $maxErrorCode >= $checkWarningCode) then $v:warningStatusId (: warning UPP status ID :)
                    else $v:okStatusId (: Ok UPP status ID :)
  
  return $uppStatus
};

declare function local:ucp-status-with-conf($chekResult as node()*, $docConf as map(*))  as xs:integer  (: XML UPP result. Output createUPP :)
{
   
  let $checkCriticalCode := $docConf('checkCriticalCode') 
  let $checkWarningCode := $docConf('checkWarningCode') 
 
  return
    if (empty($checkCriticalCode)) then 
      fn:error(xs:QName('err:UCP007'), 'invalid config: checkCriticalCode is empty') 
    else
      local:ucp-status($chekResult, $checkCriticalCode, $checkWarningCode)
};

declare function local:format-guid($guid as xs:string*) as xs:string* {
  if (matches($guid, '^(\{{0,1}([0-9a-fA-F]){32}\}{0,1})$')) then 
    functx:insert-string(functx:insert-string(functx:insert-string(functx:insert-string($guid, '-', 21), '-', 17), '-', 13), '-', 9)
  else $guid
};


