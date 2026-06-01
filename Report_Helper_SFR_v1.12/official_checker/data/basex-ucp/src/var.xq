module namespace local = "var";

import module namespace config='config' at '../config/popd-af-config.xq';
import module namespace af1Config='af1Config' at '../config/af1Config.xq';
import module namespace commonChecks='commonChecks' at '../config/commonChecks.xq';

declare variable $local:xqueryDir :=  file:resolve-path('checks', file:base-dir()) ;

declare variable $local:tmpDir := file:resolve-path('tmp', file:parent(file:base-dir()));

declare variable $local:docConfigMap := $config:docConfig;

declare variable $local:af1ConfigMap := $af1Config:af1Config('afDocs');

declare variable $local:commonChecks := $commonChecks:commonChecks;

declare variable $local:afDir :=  file:resolve-path('AF', file:base-dir());

declare variable $local:criticalStatusId := 2;

declare variable $local:warningStatusId := 1;

declare variable $local:okStatusId := 0;



