xquery version "3.0";
module namespace local = "cr";

import module namespace var ='var' at 'var.xq';

declare function local:type-map($doc as node()*, $type as xs:string*) as map(*) {
  
  let $af2Map :=
    map:for-each($var:docConfigMap('afDocs'), function($k, $v) {

      let $format := xquery:eval($v('keyXpath'), map {'' : $doc})
      return $v('formats')($format)
               ! map {'checks' : map:merge((map:remove(.,'xsd'), $var:commonChecks)), 'xsd': .('xsd')}
               ! map:merge(($v, ., map{'nsiType' : $k}))
               ! map:remove(., 'formats')
  
    })
    
    let $af1Map := 
    map:for-each($var:af1ConfigMap, function($k, $v) {

      xquery:eval($v('keyXpath'), map {'' : $doc})[1]
      ! map:merge(($v('checks'), $var:commonChecks))
      ! map:merge(($v, map{'checks': map:remove(., 'xsd'), 'xsd': .('xsd'), 'nsiType' : $k}), map{'duplicates' : 'use-last'})
  
   })
   
  let $dictFile := $var:docConfigMap('dictFile') ! ($var:afDir || .)
  
  let $map := map:merge(($af2Map, $af1Map, map{'checkCriticalCode': 50, 'dictFile': $dictFile, 'afCode': 'Не определен', 'checks': $var:commonChecks}), map{'duplicates': 'use-first'})
  return $map
};

