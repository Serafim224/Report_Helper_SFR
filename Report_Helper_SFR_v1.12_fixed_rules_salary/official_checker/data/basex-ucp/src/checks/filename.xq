declare namespace УПП = "http://пф.рф/АФ/УПП/типы";

declare variable $document as node()* external;
declare variable $params as map(*) external;

declare function local:fileNameBlock($id as xs:string, $message as xs:string, $checkCriticalCode as xs:string) as node()* {
  <УПП:БлокПроверок Название="Проверка имени файла на диске">
    <УПП:Проверка ID="{'ПОПД.ФАЙЛ.' || $id}">
        <УПП:ОписаниеПроверки>{$message}</УПП:ОписаниеПроверки>
        <УПП:КодРезультата>{$checkCriticalCode}</УПП:КодРезультата>
        <УПП:Ошибки>
            <УПП:Ошибка>
                <УПП:Строка/>
                <УПП:ПутьДоЭлемента>строка 0 символ 0</УПП:ПутьДоЭлемента>
            </УПП:Ошибка>
        </УПП:Ошибки>
    </УПП:Проверка>
  </УПП:БлокПроверок>
};

declare function local:getFilenameTemplateAF1($docTypeName as xs:string) as map(*) {
  map {
    'regexp':'^(ПФР|СФР)_([0-9]{3}-[0-9]{3}-[0-9]{6}|[0-9]{10})_[0-9]{6}_%s_[0-9]{8}_[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}(.xml)?(.XML)?$',
    'mask':'ПФР|СФР_[рег.номер]_[код ТО СФР]_[код документа]_[дата формирования файла]_[GUID].xml',
    'checkCriticalCode' : '20'
    }
};

declare function local:getFilenameTemplateAF2($docTypeName as xs:string) as map(*) {
  let $nameTemplateMap := switch ($docTypeName)
    case "СЗВ-ТД" return map {
    'regexp':'^(ПФР|СФР)_([0-9]{3}-[0-9]{3}-[0-9]{6}|[0-9]{10})_([0-9]{6}_)?%s_[0-9]{8}_[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}(.xml)?(.XML)?$',
    'mask':'ПФР|СФР_[рег.номер]_[код документа]_[дата формирования файла]_[GUID].xml',
    'checkCriticalCode' : '20'
    }
	
	
    case "ЕФС-1" return map {
    'regexp':'^(ПФР|СФР)_([0-9]{3}-[0-9]{3}-[0-9]{6}|[0-9]{10})_([0-9]{6}_)?%s_[0-9]{8}_[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}(.xml)?(.XML)?$',
    'mask':'ПФР|СФР_[рег.номер]_[код документа]_[дата формирования файла]_[GUID].xml',
    'checkCriticalCode' : '20'
    }
    case "АДВ-1"
    case "АДВ-2"
    case "АДВ-3" return map {
    'regexp':'^(ПФР|СФР)_[0-9]{6}_%s_[0-9]{8}_[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}(.xml)?(.XML)?$',
    'mask':'ПФР|СФР_[код ТО СФР]_[код документа]_[дата формирования файла]_[GUID].xml',
    'checkCriticalCode' : '20'
    }
    default return map {
    'regexp':'^(ПФР|СФР)_([0-9]{3}-[0-9]{3}-[0-9]{6}|[0-9]{10})_([0-9]{6}_)?%s_[0-9]{8}_[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}(.xml)?(.XML)?$',
    'mask':'ПФР|СФР_[рег.номер]_[код документа]_[дата формирования файла]_[GUID].xml',
    'checkCriticalCode' : '20'
    }
  return $nameTemplateMap
};

declare function local:filename-af1() as node()* {
  let $regexp := '^(PFR|SFR)-700-Y-[0-9]{4}-ORG-[0-9]{3}-[0-9]{3}-[0-9]{6}-DCK-[0-9]{5}-DPT-[0-9]{6}-DCK-[0-9]{5}(.xml)?(.XML)?$'
  let $mask := 'PFR|SFR-700-Y-[год]-ORG-[регистрационный-номер-организации-составителя]-DCK-[номер-пачки-организации]-DPT-[подразделение]-DCK-[номер-пачки-подразделения].xml'
  let $errMsgMap := map {
    '1':'Имя проверяемого файла не соответствует маске: ' || $mask,
    '3':'Имя проверяемого файла не соответствует значению тега "Имя файла" внутри документа.'
  }
  let $fileName := $params('name')
  let $nameTemplateMap := local:getFilenameTemplateAF1($params('docTypeName'))
  return 
    if (matches($fileName, $regexp)) then
      let $fileNameDoc := $document/*:ФайлПФР/*:ИмяФайла/text()
      return 
        if (lower-case($fileName) = lower-case($fileNameDoc)) then ()
        else local:fileNameBlock('3', $errMsgMap('3'), $nameTemplateMap('checkCriticalCode'))
    else local:fileNameBlock('1', $errMsgMap('1'), $nameTemplateMap('checkCriticalCode'))
};

declare function local:filename-af2() as node()* {
  let $nameTemplateMap := local:getFilenameTemplateAF2($params('docTypeName'))
  let $regexpTemplate := $nameTemplateMap('regexp')
  let $mask := $nameTemplateMap('mask')
  let $docTypeName := $params('docTypeName')
  let $fileName := $params('name')
  let $regexp := replace($regexpTemplate, '%s', $docTypeName)
  let $errMsgMap := map {
    '1':'Имя проверяемого файла не соответствует маске: ' || $mask,
    '2':'Значение элемента "Регистрационный номер" в документе должно соответствовать регистрационному номеру в имени проверяемого файла данных.'
  }
  return 
    if (matches($fileName, $regexp)) then
      if ($docTypeName = ('АДВ-1', 'АДВ-2', 'АДВ-3')) then ()
      else
          let $regNumDoc := $params('regNum')
          (:let $regNumFile := substring($fileName, 4, 18):)
		  (:let $regNumFile := substring($fileName, 5, 14):)
		  
		  let $regNumFile10 := substring($fileName, 5, 10)
		  let $regNumFile14 := substring($fileName, 5, 14)
		  (:
          let $regNumFile2 := if (compare(substring($fileName, 8, 1), '-')) then substring($fileName, 5, 14) else substring($fileName, 5, 10)
		  :)
          return
            if ((lower-case($regNumDoc) = lower-case($regNumFile10)) or (lower-case($regNumDoc) = lower-case($regNumFile14)) )then ()
            else local:fileNameBlock('2', $errMsgMap('2'), $nameTemplateMap('checkCriticalCode'))
    else local:fileNameBlock('1', $errMsgMap('1'), $nameTemplateMap('checkCriticalCode'))
};

if ($params('afType') = '1') then local:filename-af1() else local:filename-af2()