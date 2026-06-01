xquery version "3.1";

module namespace local = "docInfo";

import module namespace functx = 'http://www.functx.com';

declare function local:map-doc($doc as document-node()*, $type as xs:string*, $checks as map(*), $params as map(*)) as map(*)* {
  
  switch($type)
  
     case '3019' return local:map-3019($doc, $params)
     case '3020' return local:map-3020($doc, $params)
     case '80300' return local:map-80300($doc, $params)
     case '415' return local:map-415($doc, $checks)
     case '417' return local:map-417($doc, $checks)
     case '418' return local:map-418($doc, $checks)
     case '419' return local:map-419($doc, $checks)
     case '420' return local:map-420($doc, $checks)
     case '395' return local:map-395($doc, $checks)
     case '80027' return local:map-80027($doc, $checks)
     case '80028' return local:map-80028($doc, $checks)
     case '80033' return local:map-80033($doc, $checks)
     case '80034' return local:map-80034($doc, $checks)
     case '80290' return local:map-80290($doc, $checks, $params)
     case '80311' return local:map-80311($doc, $checks, $params)
     case '80295' return local:map-80295($doc, $checks)
     case '80296' return local:map-80296($doc, $checks)
     case '80297' return local:map-80297($doc, $checks)
     case '80298' return local:map-80298($doc, $checks)
     case '101'
     case '102' 
     case '103' return local:map-101-102-103($doc, $checks, $type, $params)
     case '201'
     case '501'
     case '902' return local:map-201-501-902($doc, $checks, $type)

     default return map{}

};

declare function local:map-415($doc as document-node(), $checks as map(*)) as map(*) {

  let $xml := $doc/*:ЭДПФР[1]/*:СЗВ-М[1]

  let $maxCode := $checks ! max(map:for-each(., function($k, $v){$v('maxCode')})) (: В пакете СЗВ-М может быть только один документ типа СЗВ-М, поэтому статус этого документа является статусом всего УПП :)

  return map {
        "ИНН" : functx:if-absent($xml/*:Страхователь[1]/*:ИНН[1]/string(), ()),
        "КПП" : functx:if-absent($xml/*:Страхователь[1]/*:КПП[1]/string(), ()),
        "НаименованиеКраткое" : functx:if-absent($xml/*:Страхователь[1]/*:НаименованиеКраткое[1]/string(), ()),
        "РегистрационныйНомер" : functx:if-absent($xml/*:Страхователь[1]/*:РегНомер[1]/string(), ()),
        "ОтчетныйГод" : functx:if-absent($xml/*:ОтчетныйПериод[1]/*:КалендарныйГод[1]/string(), ()),
        "ОтчетныйМесяц" : functx:if-absent($xml/*:ОтчетныйПериод[1]/*:Месяц[1]/string(), ()),
        "НомерКорректировки" : functx:if-absent($xml/*:ТипФормы[1]/string(), ()),
        "КоличествоЗЛ" : fn:count($xml/*:СписокЗЛ[1]/*:ЗЛ),
        "РезультатПроверки" : if ($maxCode >= 50) then "Документ не принят" else if ($maxCode >= 30) then "Документ принят частично" else "Документ принят",
        "maxCode" : $maxCode
              }

};

declare function local:map-417($doc as document-node(), $checks as map(*)) as map(*) {

  let $xml := $doc/*:ЭДПФР[1]/*:СЗВ-СТАЖ[1]
  let $maxCode := $checks ! max(map:for-each(., function($k, $v){$v('maxCode')}))

  return map {
        "ИНН" : functx:if-absent($xml/*:Страхователь[1]/*:ИНН[1]/string(), ()),
        "КПП" : functx:if-absent($xml/*:Страхователь[1]/*:КПП[1]/string(), ()),
        "НаименованиеОрганизации" : functx:if-absent($xml/*:Страхователь[1]/*:Наименование[1]/string(), ()),
        "РегистрационныйНомер" : functx:if-absent($xml/*:Страхователь[1]/*:РегНомер[1]/string(), ()),
        "ОтчетныйГод" : functx:if-absent($xml/*:ОтчетныйПериод[1]/*:Год[1]/string(), ()),
        "ОтчетныйПериод" : functx:if-absent($xml/*:ОтчетныйПериод[1]/*:Код[1]/string(), ()),
        "НомерКорректировки" : functx:if-absent($xml/*:Тип[1]/string(), ()),
        "КоличествоЗЛ" : functx:if-absent($doc/*:ЭДПФР[1]/*:ОДВ-1[1]/*:КоличествоЗЛ[1]/string(), ()),
        "РезультатПроверки" : if ($maxCode >= 50) then "Документ не принят" else if ($maxCode >= 30) then "Документ принят частично" else "Документ принят",
        "maxCode" : $maxCode
      }

};

declare function local:map-418($doc as document-node(), $checks as map(*)) as map(*) {

  let $xml := $doc/*:ЭДПФР[1]/*:СЗВ-ИСХ[1]
  let $maxCode := $checks ! max(map:for-each(., function($k, $v){$v('maxCode')}))

  return map {
        "ИНН" : functx:if-absent($xml/*:Страхователь[1]/*:ИНН[1]/string(), ()),
        "КПП" : functx:if-absent($xml/*:Страхователь[1]/*:КПП[1]/string(), ()),
        "НаименованиеОрганизации" : functx:if-absent($xml/*:Страхователь[1]/*:Наименование[1]/string(), ()),
        "РегистрационныйНомер" : functx:if-absent($xml/*:Страхователь[1]/*:РегНомер[1]/string(), ()),
        "ОтчетныйГод" : functx:if-absent($xml/*:ОтчетныйПериод[1]/*:Год[1]/string(), ()),
        "ОтчетныйПериод" : functx:if-absent($xml/*:ОтчетныйПериод[1]/*:Код[1]/string(), ()),
        "КоличествоЗЛ" : functx:if-absent($doc/*:ЭДПФР[1]/*:ОДВ-1[1]/*:КоличествоЗЛ[1]/string(), ()),
        "РезультатПроверки" : if ($maxCode >= 30) then "Документ не принят" else "Документ принят",
        "maxCode" : $maxCode
      }

};

declare function local:map-419($doc as document-node(), $checks as map(*)) as map(*) {

  let $xml := $doc/*:ЭДПФР[1]/*:СЗВ-КОРР[1]
  let $maxCode := $checks ! max(map:for-each(., function($k, $v){$v('maxCode')}))

  return map {
        "ИНН" : functx:if-absent($xml/*:Страхователь[1]/*:ИНН[1]/string(), ()),
        "КПП" : functx:if-absent($xml/*:Страхователь[1]/*:КПП[1]/string(), ()),
        "НаименованиеОрганизации" : functx:if-absent($xml/*:Страхователь[1]/*:Наименование[1]/string(), ()),
        "РегистрационныйНомер" : functx:if-absent($xml/*:Страхователь[1]/*:РегНомер[1]/string(), ()),
        "ОтчетныйГод" : functx:if-absent($xml/*:ОтчетныйПериод[1]/*:Год[1]/string(), ()),
        "ОтчетныйПериод" : functx:if-absent($xml/*:ОтчетныйПериод[1]/*:Код[1]/string(), ()),
        "НомерКорректировки" : functx:if-absent($xml/*:Тип[1]/string(), ()),
        "КоличествоЗЛ" : functx:if-absent($doc/*:ЭДПФР[1]/*:ОДВ-1[1]/*:КоличествоЗЛ[1]/string(), ()),
        "РезультатПроверки" : if ($maxCode >= 30) then "Документ не принят" else "Документ принят",
        "maxCode" : $maxCode
      }

};

declare function local:map-420($doc as document-node(), $checks as map(*)) as map(*) {

  let $xml := $doc/*:ЭДПФР[1]/*:ОДВ-1[1]
  let $maxCode := $checks ! max(map:for-each(., function($k, $v){$v('maxCode')}))

  return map {
        "ИНН" : functx:if-absent($xml/*:Страхователь[1]/*:ИНН[1]/string(), ()),
        "КПП" : functx:if-absent($xml/*:Страхователь[1]/*:КПП[1]/string(), ()),
        "НаименованиеОрганизации" : functx:if-absent($xml/*:Страхователь[1]/*:Наименование[1]/string(), ()),
        "РегистрационныйНомер" : functx:if-absent($xml/*:Страхователь[1]/*:РегНомер[1]/string(), ()),
        "ОтчетныйГод" : functx:if-absent($xml/*:ОтчетныйПериод[1]/*:Год[1]/string(), ()),
        "ОтчетныйПериод" : functx:if-absent($xml/*:ОтчетныйПериод[1]/*:Код[1]/string(), ()),
        "НомерКорректировки" : functx:if-absent($xml/*:Тип[1]/string(), ()),
        "РезультатПроверки" : if ($maxCode >= 30) then "Документ не принят" else "Документ принят",
        "maxCode" : $maxCode
      }

};

declare function local:map-395($doc as document-node(), $checks as map(*)) as map(*) {

  let $xml := $doc/*:ЭДПФР[1]/*:СЗВ-ТД[1]
  let $maxCode := $checks ! max(map:for-each(., function($k, $v){$v('maxCode')}))

  return map {
        "ИНН" : functx:if-absent($xml/*:Работодатель[1]/*:ИНН[1]/string(), ()),
        "КПП" : functx:if-absent($xml/*:Работодатель[1]/*:КПП[1]/string(), ()),
        "НаименованиеОрганизации" : functx:if-absent($xml/*:Работодатель[1]/*:НаименованиеОрганизации[1]/string(), ()),
        "РегистрационныйНомер" : functx:if-absent($xml/*:Работодатель[1]/*:РегНомер[1]/string(), ()),
        "ОтчетныйГод" : functx:if-absent($xml/*:ОтчетныйПериод[1]/*:КалендарныйГод[1]/string(), ()),
        "ОтчетныйМесяц" : functx:if-absent($xml/*:ОтчетныйПериод[1]/*:Месяц[1]/string(), ()),
        "КоличествоЗЛ" : count($xml/*:ЗЛ),
        "РезультатПроверки" : if ($maxCode >= 50) then "Документ не принят" else if ($maxCode >= 30) then "Документ принят частично" else "Документ принят",
        "maxCode" : $maxCode
      }

};

declare function local:map-80027($doc as document-node(), $checks as map(*)) as map(*) {

  let $xml := $doc/*:ЭДПФР[1]/*:ЗПЭД[1]/*:Страхователь[1]/*:ЮЛ[1]
  let $maxCode := $checks ! max(map:for-each(., function($k, $v){$v('maxCode')}))

  return map {
        "ИНН" : functx:if-absent($xml/*:ИНН[1]/string(), ()),
        "КПП" : functx:if-absent($xml/*:КПП[1]/string(), ()),
        "НаименованиеОрганизации" : functx:if-absent($xml/*:Наименование[1]/string(), ()),
        "НаименованиеКраткое" : functx:if-absent($xml/*:НаименованиеКраткое[1]/string(), ()),
        "РегистрационныйНомер" : functx:if-absent($xml/*:РегНомер[1]/string(), ()),
        "РезультатПроверки" : if ($maxCode >= 30) then "Документ не принят" else "Документ принят",
        "maxCode" : $maxCode
      }

};

declare function local:map-80028($doc as document-node(), $checks as map(*)) as map(*) {

  let $xml := $doc/*:ЭДПФР[1]/*:ЗОЭД[1]/*:Страхователь[1]/*:ЮЛ[1]
  let $maxCode := $checks ! max(map:for-each(., function($k, $v){$v('maxCode')}))

  return map {
        "ИНН" : functx:if-absent($xml/*:ИНН[1]/string(), ()),
        "КПП" : functx:if-absent($xml/*:КПП[1]/string(), ()),
        "НаименованиеОрганизации" : functx:if-absent($xml/*:Наименование[1]/string(), ()),
        "НаименованиеКраткое" : functx:if-absent($xml/*:НаименованиеКраткое[1]/string(), ()),
        "РегистрационныйНомер" : functx:if-absent($xml/*:РегНомер[1]/string(), ()),
        "РезультатПроверки" : if ($maxCode >= 30) then "Документ не принят" else "Документ принят",
        "maxCode" : $maxCode
      }

};

declare function local:map-80033($doc as document-node(), $checks as map(*)) as map(*) {

  let $xml := $doc/*:ЭДПФР[1]/*:УПУП[1]/*:Страхователь[1]/*:ЮЛ[1]
  let $maxCode := $checks ! max(map:for-each(., function($k, $v){$v('maxCode')}))

  return map {
        "ИНН" : functx:if-absent($xml/*:ИНН[1]/string(), ()),
        "КПП" : functx:if-absent($xml/*:КПП[1]/string(), ()),
        "НаименованиеОрганизации" : functx:if-absent($xml/*:Наименование[1]/string(), ()),
        "НаименованиеКраткое" : functx:if-absent($xml/*:НаименованиеКраткое[1]/string(), ()),
        "РегистрационныйНомер" : functx:if-absent($xml/*:РегНомер[1]/string(), ()),
        "РезультатПроверки" : if ($maxCode >= 30) then "Документ не принят" else "Документ принят",
        "maxCode" : $maxCode
      }

};

declare function local:map-80034($doc as document-node(), $checks as map(*)) as map(*) {

  let $xml := $doc/*:ЭДПФР[1]/*:УПРУП[1]/*:Страхователь[1]/*:ЮЛ[1]
  let $maxCode := $checks ! max(map:for-each(., function($k, $v){$v('maxCode')}))

  return map {
        "ИНН" : functx:if-absent($xml/*:ИНН[1]/string(), ()),
        "КПП" : functx:if-absent($xml/*:КПП[1]/string(), ()),
        "НаименованиеОрганизации" : functx:if-absent($xml/*:Наименование[1]/string(), ()),
        "НаименованиеКраткое" : functx:if-absent($xml/*:НаименованиеКраткое[1]/string(), ()),
        "РегистрационныйНомер" : functx:if-absent($xml/*:РегНомер[1]/string(), ()),
        "РезультатПроверки" : if ($maxCode >= 30) then "Документ не принят" else "Документ принят",
        "maxCode" : $maxCode
      }

};

declare function local:map-80290($doc as document-node(), $checks as map(*), $params as map(*)) as map(*) {

  let $xml := $doc/*:ЭДПФР[1]/*:ЕФС-1[1]
  let $maxCode := $checks ! max(map:for-each(., function($k, $v){$v('maxCode')}))

  return map {
        "ИНН" : functx:if-absent($xml/*:Страхователь[1]/*:ИНН[1]/string(), ()),
        "КПП" : functx:if-absent($xml/*:Страхователь[1]/*:КПП[1]/string(), ()),
        "НаименованиеОрганизации" : functx:if-absent($xml/*:Страхователь[1]/*:Наименование[1]/string(), ()),
        "РегистрационныйНомер" : functx:if-empty($params('regnum-ais2-insurer'), functx:if-absent($xml/*:Страхователь[1]/*:РегНомер[1]/string(), ())),
        "КоличествоЗЛ" : count($xml/*:СЗВ/*:ЗЛ),
        "РезультатПроверки" : if ($maxCode >= 50) then "Документ не принят" else if ($maxCode >= 30) then "Документ принят частично" else "Документ принят",
        "maxCode" : $maxCode
      }

};

declare function local:map-80311($doc as document-node(), $checks as map(*), $params as map(*)) as map(*) {

  let $xml := $doc/*:ЭДПФР[1]/*:СЗВ-ДСО[1]

  let $maxCode := $checks ! max(map:for-each(., function($k, $v){$v('maxCode')}))
  let $numKorr := if ((compare(functx:if-absent($xml/*:ТипСведений[1]/string(), ()), 'ИСХД') = 0)) then '0'
                  else if ((compare(functx:if-absent($xml/*:ТипСведений[1]/string(), ()), 'ОТМН') = 0)) then '1'
                  else if ((compare(functx:if-absent($xml/*:ТипСведений[1]/string(), ()), 'КОРР') = 0)) then '2'
                  else if ((compare(functx:if-absent($xml/*:ТипСведений[1]/string(), ()), 'ПЕНС') = 0)) then '3'
                  else()

  return map {
        "ИНН" : functx:if-absent($xml/*:Работодатель[1]/*:ИНН[1]/string(), ()),
        "КПП" : functx:if-absent($xml/*:Работодатель[1]/*:КПП[1]/string(), ()),
        "НаименованиеОрганизации" : functx:if-absent($xml/*:Работодатель[1]/*:НаименованиеОрганизации[1]/string(), ()),
        "РегистрационныйНомер" : functx:if-empty($params('regnum-ais2-insurer'), functx:if-absent($xml/*:Работодатель[1]/*:РегНомер[1]/string(), ())),
        "ОтчетныйГод" : functx:if-absent($xml/*:Год/string(), ()),
        "НомерКорректировки" : $numKorr,
        (:
        "НомерКорректировки" : functx:if-absent($xml/*:ТипСведений[1]/string(), ()),
        :)
        "КоличествоЗЛ" : fn:count($xml/*:ЗЛ),
        "РезультатПроверки" : if ($maxCode >= 50) then "Документ не принят" else if ($maxCode >= 30) then "Документ принят частично" else "Документ принят",
        "maxCode" : $maxCode
              }

};

declare function local:map-80295($doc as document-node(), $checks as map(*)) as map(*) {

  let $xml := $doc/*:ЭДПФР[1]/*:СЗВ-БЮДЖ[1]
  let $maxCode := $checks ! max(map:for-each(., function($k, $v){$v('maxCode')}))

  return map {
        "ИНН" : functx:if-absent($xml/*:Страхователь[1]/*:ИНН[1]/string(), ()),
        "КПП" : functx:if-absent($xml/*:Страхователь[1]/*:КПП[1]/string(), ()),
        "НаименованиеКраткое" : functx:if-absent($xml/*:Страхователь[1]/*:Наименование[1]/string(), ()),
        "РегистрационныйНомер" : functx:if-absent($xml/*:Страхователь[1]/*:РегНомер[1]/string(), ()),
        "ОтчетныйГод" : functx:if-absent($xml/*:СЗВ[1]/*:ЗЛ[1]/*:СЗПГос[1]/*:ОтчетныйПериод[1]/*:Год[1]/string(), ()),
        "ОтчетныйПериод" : functx:if-absent($xml/*:СЗВ[1]/*:ЗЛ[1]/*:СЗПГос[1]/*:ОтчетныйПериод[1]/*:Код[1]/string(), ()),
        "НомерКорректировки" : functx:if-absent($xml/*:СЗВ[1]/*:ЗЛ[1]/*:СЗПГос[1]/*:Тип[1]/string(), ()),
        "КоличествоЗЛ" : count($xml/*:СЗВ/*:ЗЛ),
        "РезультатПроверки" : if ($maxCode >= 50) then "Документ не принят" else if ($maxCode >= 30) then "Документ принят частично" else "Документ принят",
        "maxCode" : $maxCode
      }

};

declare function local:map-80296($doc as document-node(), $checks as map(*)) as map(*) {

  let $xml := $doc/*:ЭДПФР[1]/*:СЗВ-ТД-ЕФС[1]
  let $maxCode := $checks ! max(map:for-each(., function($k, $v){$v('maxCode')}))

  return map {
        "ИНН" : functx:if-absent($xml/*:Работодатель[1]/*:ИНН[1]/string(), ()),
        "КПП" : functx:if-absent($xml/*:Работодатель[1]/*:КПП[1]/string(), ()),
        "НаименованиеОрганизации" : functx:if-absent($xml/*:Работодатель[1]/*:НаименованиеОрганизации[1]/string(), ()),
        "РегистрационныйНомер" : functx:if-absent($xml/*:Работодатель[1]/*:РегНомер[1]/string(), ()),
        "КоличествоЗЛ" : count($xml/*:ЗЛ),
        "РезультатПроверки" : if ($maxCode >= 50) then "Документ не принят" else if ($maxCode >= 30) then "Документ принят частично" else "Документ принят",
        "maxCode" : $maxCode
      }

};
declare function local:map-80297($doc as document-node(), $checks as map(*)) as map(*) {

  let $xml := $doc/*:ЭДПФР[1]/*:СЗВ-СТАЖ-ЕФС[1]
  let $maxCode := $checks ! max(map:for-each(., function($k, $v){$v('maxCode')}))

  return map {
        "ИНН" : functx:if-absent($xml/*:Страхователь[1]/*:ИНН[1]/string(), ()),
        "КПП" : functx:if-absent($xml/*:Страхователь[1]/*:КПП[1]/string(), ()),
        "НаименованиеКраткое" : functx:if-absent($xml/*:Страхователь[1]/*:Наименование[1]/string(), ()),
        "РегистрационныйНомер" : functx:if-absent($xml/*:Страхователь[1]/*:РегНомер[1]/string(), ()),
        "ОтчетныйГод" : functx:if-absent($xml/*:ОтчетныйПериод[1]/*:Год[1]/string(), ()),
        "НомерКорректировки" : functx:if-absent($xml/*:Тип[1]/string(), ()),
        "КоличествоЗЛ" : count($xml/*:ЗЛ),
        "РезультатПроверки" : if ($maxCode >= 50) then "Документ не принят" else if ($maxCode >= 30) then "Документ принят частично" else "Документ принят",
        "maxCode" : $maxCode
      }

};

declare function local:map-80298($doc as document-node(), $checks as map(*)) as map(*) {

  let $xml := $doc/*:ЭДПФР[1]/*:ЕФС-ОДВ-1[1]
  let $maxCode := $checks ! max(map:for-each(., function($k, $v){$v('maxCode')}))

  return map {
        "ИНН" : functx:if-absent($xml/*:Страхователь[1]/*:ИНН[1]/string(), ()),
        "КПП" : functx:if-absent($xml/*:Страхователь[1]/*:КПП[1]/string(), ()),
        "НаименованиеКраткое" : functx:if-absent($xml/*:Страхователь[1]/*:Наименование[1]/string(), ()),
        "РегистрационныйНомер" : functx:if-absent($xml/*:Страхователь[1]/*:РегНомер[1]/string(), ()),
        "ОтчетныйГод" : functx:if-absent($xml/*:ОтчетныйПериод[1]/*:Год[1]/string(), ()),
        "ОтчетныйМесяц" : functx:if-absent($xml/*:ОтчетныйПериод[1]/*:Код[1]/string(), ()),
        "НомерКорректировки" : functx:if-absent($xml/*:Тип[1]/string(), ()),
        "КоличествоЗЛ" : count($xml/*:ЗЛ),
        "РезультатПроверки" : if ($maxCode >= 30) then "Документ не принят" else "Документ принят",
        "maxCode" : $maxCode
      }

};

declare function local:map-3020($doc as document-node(), $params as map(*)) as map(*) {

  let $period := $doc/*:nalprovRequest/*:НалПров[1]/*:СведНалПров[1]/*:СвРешРезНППл[1] ! map{"ОтчетныйПериод" : @Период/string(), "ОтчетныйГод" : @ОтчГод/string()}

  let $xml := $doc/*:nalprovRequest/*:НалПров[1]/*:СведПлат/*[1]

  let $svedPlat :=

    switch(string(local-name($xml)))
      case 'СведЮЛ' return
          map {
                "НаименованиеКраткое" : functx:if-absent($xml/@НаимОрг/string(), ()),
                "ИНН" :  functx:if-absent($xml/@ИННЮЛ/string(), ()),
                "КПП" : functx:if-absent($xml/@КПП/string(), ()),
                "РегистрационныйНомер"           : $params('regNum')
              }
      case 'СведФЛ' return
          map {
                "ИНН" : functx:if-absent($xml/@ИННФЛ/string(), ()),
                "НаименованиеКраткое" : $xml/*:ФИО !  (@Фамилия/string() || ' ' || @Имя/string() || ' ' || @Отчество/string()),
                "РегистрационныйНомер"           : $params('regNum')
              }
      default return
          map {
                "НаименованиеКраткое" : (),
                "ИНН"     : (),
                "КПП"     : (),
                "РегистрационныйНомер"           : $params('regNum')
              }

  return map:merge(($svedPlat, $period))

};

declare function local:map-3019($doc as document-node(), $params as map(*)) as map(*) {

  let $period := $doc/*:raschopsRequest/*:РасчОПС[1] ! map{"ОтчетныйПериод" : @Период/string(), "ОтчетныйГод" : @ОтчетГод/string(), "НомерКорректировки" : @НомКорр/string()}

  let $xml := $doc/*:raschopsRequest/*:РасчОПС[1]/*:СведПлат/*[1]

  let $svedPlat :=

    switch(string(local-name($xml)))

     case 'СведЮЛ' return
         map {
               "НаименованиеКраткое" : functx:if-absent($xml/@НаимОрг/string(), ()),
               "ИНН"   : functx:if-absent($xml/@ИННЮЛ/string(), ()),
               "КПП"   : functx:if-absent($xml/@КПП/string(), ()),
               "РегистрационныйНомер"           : $params('regNum')
             }

     case 'СведФЛ' return
         map {
               "ИНН" : functx:if-absent($xml/*:ИННФЛ/string(), ()),
               "НаименованиеКраткое" : $xml/*:ФИО !  (@Фамилия/string() || ' ' || @Имя/string() || ' ' || @Отчество/string()),
               "РегистрационныйНомер"           : $params('regNum')
             }

     case 'СведГлКФХ' return
         map {
               "ИНН" : functx:if-absent($xml/@ИННФЛ/string(), ()),
               "НаименованиеКраткое" :  $xml/*:ФИОГлКФХ ! (@Фамилия/string() || ' ' || @Имя/string() || ' ' || @Отчество/string()),
               "РегистрационныйНомер"           : $params('regNum')
             }

     case 'СведИП' return
         map {
               "ИНН" :  functx:if-absent($xml/@ИННФЛ/string(), ()),
               "НаименованиеКраткое" : $xml/*:ФИОИП ! (@Фамилия/string() || ' ' || @Имя/string() || ' ' || @Отчество/string()),
               "РегистрационныйНомер"           : $params('regNum')
             }

     case 'СведИПАУСН' return
         map {
               "ИНН" :  functx:if-absent($xml/@ИННФЛ/string(), ()),
               "НаименованиеКраткое" : $xml/*:ФИОИП ! (@Фамилия/string() || ' ' || @Имя/string() || ' ' || @Отчество/string()),
               "РегистрационныйНомер"           : $params('regNum')
             }

     default  return
         map {
               "НаименованиеКраткое" : (),
               "ИНН"     : (),
               "КПП"     : (),
               "РегистрационныйНомер"           : $params('regNum')
             }

    return map:merge(($svedPlat, $period))

};

declare function local:map-80300($doc as document-node(), $params as map(*)) as map(*) {

  let $period := $doc/*:raschopsmRequest/*:РасчСВ_ОПСОССОМС[1] ! map{"ОтчетныйПериод" : @Период/string(), "ОтчетныйГод" : @ОтчетГод/string(), "НомерКорректировки" : @НомКорр/string()}

  let $xml := $doc/*:raschopsmRequest/*:РасчСВ_ОПСОССОМС[1]/*:СвНП/*[1]

  let $svedPlat :=

    switch(string(local-name($xml)))

      case 'СведЮЛ' return
          map {
                "НаименованиеКраткое"  : functx:if-absent($xml/@НаимОрг/string(), ()),
                "ИНН"                  : functx:if-absent($xml/@ИННЮЛ/string(), ()),
                "КПП"                  : functx:if-absent($xml/@КПП/string(), ()),
                "РегистрационныйНомер" : $params('regNum')
              }

      case 'СведФЛ' return
          map {
                "ИНН"                  : functx:if-absent($xml/*:ИННФЛ/string(), ()),
                "НаименованиеКраткое"  : $xml/*:ФИО !  (@Фамилия/string() || ' ' || @Имя/string() || ' ' || @Отчество/string()),
                "РегистрационныйНомер" : $params('regNum')
              }

      case 'СведГлКФХ' return
          map {
                "ИНН"                  : functx:if-absent($xml/@ИННФЛ/string(), ()),
                "НаименованиеКраткое"  : $xml/*:ФИОГлКФХ ! (@Фамилия/string() || ' ' || @Имя/string() || ' ' || @Отчество/string()),
                "РегистрационныйНомер" : $params('regNum')
              }

      case 'СведИП' return
          map {
                "ИНН"                  : functx:if-absent($xml/@ИННФЛ/string(), ()),
                "НаименованиеКраткое"  : $xml/*:ФИОИП ! (@Фамилия/string() || ' ' || @Имя/string() || ' ' || @Отчество/string()),
                "РегистрационныйНомер" : $params('regNum')
              }

      case 'СведИПАУСН' return
          map {
                "ИНН"                  : functx:if-absent($xml/@ИННФЛ/string(), ()),
                "НаименованиеКраткое"  : $xml/*:ФИОИП ! (@Фамилия/string() || ' ' || @Имя/string() || ' ' || @Отчество/string()),
                "РегистрационныйНомер" : $params('regNum')
              }

      default return
          map {
                "НаименованиеКраткое"  : (),
                "ИНН"                  : (),
                "КПП"                  : (),
                "РегистрационныйНомер" : $params('regNum')
              }

    return map:merge(($svedPlat, $period))

};

declare function local:map-101-102-103($doc as document-node(), $checks as map(*), $docType as xs:string, $params as map(*)) as map(*) {

  let $xml := if ($params('afType') = '1') then $doc//*:ВХОДЯЩАЯ_ОПИСЬ[1] else $doc/*:ЭДПФР[1]
  let $maxCode := $checks ! max(map:for-each(., function($k, $v){$v('maxCode')}))

  return
    if ($params('afType') = '1') then
      map {
        "ИНН" : functx:if-absent($xml/*:СоставительПачки[1]/*:НалоговыйНомер[1]/*:ИНН[1]/string(), ()),
        "КПП" : functx:if-absent($xml/*:СоставительПачки[1]/*:НалоговыйНомер[1]/*:КПП[1]/string(), ()),
        "КодЕГРИП" : functx:if-absent($xml/*:СоставительПачки[1]/*:КодЕГРИП[1]/string(), ()),
        "КодЕГРЮЛ" : functx:if-absent($xml/*:СоставительПачки[1]/*:КодЕГРЮЛ[1]/string(), ()),
        "Форма" : functx:if-absent($xml/*:СоставительПачки[1]/*:Форма[1]/string(), ()),
        "НаименованиеОрганизации" : functx:if-absent($xml/*:СоставительПачки[1]/*:НаименованиеОрганизации[1]/string(), ()),
        "НаименованиеКраткое" : functx:if-absent($xml/*:СоставительПачки[1]/*:НаименованиеКраткое[1]/string(), ()),
        "РегистрационныйНомер" : functx:if-absent($xml/*:СоставительПачки[1]/*:РегистрационныйНомер[1]/string(), ()),
        "НаименованиеПодразделения" : functx:if-absent($xml/*:СоставительПачки[1]/*:Подразделение[1]/*:НаименованиеПодразделения[1]/string(), ()),
        "НомерПодразделения" : functx:if-absent($xml/*:СоставительПачки[1]/*:Подразделение[1]/*:НомерПодразделения[1]/string(), ()),
        "КоличествоЗЛ" : fn:count($xml/*:СоставДокументов[1]/*:НаличиеДокументов[1]/*:Количество),
        "maxCode" : $maxCode
      }
    else
      map {
        "ИНН" : functx:if-absent($xml/*:СлужебнаяИнформация[1]/*:Составитель[1]/*:ИНН[1]/string(), ()),
        "КПП" : functx:if-absent($xml/*:СлужебнаяИнформация[1]/*:Составитель[1]/*:КПП[1]/string(), ()),
        "НаименованиеКраткое" : functx:if-absent($xml/*:СлужебнаяИнформация[1]/*:Составитель[1]/*:НаименованиеКраткое[1]/string(), ()),
        "РегистрационныйНомер" : functx:if-absent($xml/*:СлужебнаяИнформация[1]/*:Составитель[1]/*:РегНомер[1]/string(), ()),
        "КоличествоЗЛ" : '1',
        "maxCode" : $maxCode
      }
};

declare function local:map-201-501-902($doc as document-node(), $checks as map(*), $docType as xs:string) as map(*) {

  let $xml := if ($docType = '501') then $doc//*:ВХОДЯЩАЯ_ОПИСЬ_РЕЕСТРА[1] else $doc//*:ВХОДЯЩАЯ_ОПИСЬ[1]
  let $maxCode := $checks ! max(map:for-each(., function($k, $v){$v('maxCode')}))
  
  return map {
        "ИНН" : functx:if-absent($xml/*:СоставительПачки[1]/*:НалоговыйНомер[1]/*:ИНН[1]/string(), ()), 
        "КПП" : functx:if-absent($xml/*:СоставительПачки[1]/*:НалоговыйНомер[1]/*:КПП[1]/string(), ()),
        "КодЕГРИП" : functx:if-absent($xml/*:СоставительПачки[1]/*:КодЕГРИП[1]/string(), ()),
        "КодЕГРЮЛ" : functx:if-absent($xml/*:СоставительПачки[1]/*:КодЕГРЮЛ[1]/string(), ()),
        "Форма" : functx:if-absent($xml/*:СоставительПачки[1]/*:Форма[1]/string(), ()),
        "НаименованиеОрганизации" : functx:if-absent($xml/*:СоставительПачки[1]/*:НаименованиеОрганизации[1]/string(), ()),
        "НаименованиеКраткое" : functx:if-absent($xml/*:СоставительПачки[1]/*:НаименованиеКраткое[1]/string(), ()),
        "РегистрационныйНомер" : functx:if-absent($xml/*:СоставительПачки[1]/*:РегистрационныйНомер[1]/string(), ()),
        "НаименованиеПодразделения" : functx:if-absent($xml/*:СоставительПачки[1]/*:Подразделение[1]/*:НаименованиеПодразделения[1]/string(), ()),
        "НомерПодразделения" : functx:if-absent($xml/*:СоставительПачки[1]/*:Подразделение[1]/*:НомерПодразделения[1]/string(), ()),
        "КоличествоЗЛ" : if ($docType = '902') then $xml/*:СоставДокументов[1]/*:НаличиеДокументов[1]/*:Количество[1]/string() else fn:count($xml/*:СоставДокументов[1]/*:НаличиеДокументов[1]/*:Количество),
        "maxCode" : $maxCode
      }
  
};

declare function local:is-service-info($packageTypeCode as xs:integer*, $docTypeCode as xs:string) as xs:boolean {
  switch($packageTypeCode)
    case 425 return $docTypeCode = ('3019', '80300')
    default return false()
};

declare function local:is-fill-counteragent($doc as document-node()*, $type as xs:string*) as xs:boolean {  
  switch($type)
    case '80027' return exists($doc/*:ЭДПФР[1]/*:ЗПЭД[1]/*:Страхователь[1]/*:ЮЛ[1])
    case '80028' return exists($doc/*:ЭДПФР[1]/*:ЗОЭД[1]/*:Страхователь[1]/*:ЮЛ[1])
    case '80033' return exists($doc/*:ЭДПФР[1]/*:УПУП[1]/*:Страхователь[1]/*:ЮЛ[1])
    case '80034' return exists($doc/*:ЭДПФР[1]/*:УПРУП[1]/*:Страхователь[1]/*:ЮЛ[1])
    default return true()
};

(:
let $doc := doc("C:\Users\Roman.Nerush\Dropbox\fns\raschops\rashops3.xml")
let $doc2 := doc("C:\Users\Roman.Nerush\Dropbox\fns\nalog\VO_NALPROV_008689_034012_2017_01_30_c9da9a95975f470c8493b6a0f0ffa646 (1).xml")

return (
  local:map-doc($doc2, '3020'),
  local:map-doc($doc, '3019')
)
:)
