xquery version "3.0";
module namespace local = "support";

 import module namespace s = 'java:com.rstyle.popd.ui.service.checking.SupportingModule';

declare function local:validateXsd($docFile as xs:string,  $xsd as xs:string) as item()* {
   s:validateXsd($docFile,  $xsd)
};

declare function local:validateEncoding($docFile as xs:string,  $encoding as xs:string) as item()* {
   s:validateEncoding($docFile, $encoding)
};

declare function local:logInfo($message as xs:string*) as item()* {
   s:logInfo($message)
};

declare function local:logDebug($message as xs:string*) as item()* {
   s:logDebug($message)
};

declare function local:logError($message as xs:string*) as item()* {
   s:logError($message)
};
