xquery version "3.0";

import module namespace ucp='core' at 'lib/ucp-core.xq';
import module namespace functx = 'http://www.functx.com';

declare variable $docFiles as xs:string* := (
  (: 'c:\Projects\Pfr\ucp\АФ.2.22.4д%2011.04.2018\Примеры\ВС\Входящие\ПФР_034-012-008689_034012_СЗВ-М_20170101_2ef6aedc-1c68-4a17-a9f0-cec6b2ec81c7.xml' :)
  'c:\Users\Alexander.Makeev\Downloads\PFR-700-Y-2013-ORG-034-005-000023-DCK-00405-DPT-000000-DCK-00000.xml'
  (: 'c:\Users\Alexander.Makeev\Downloads\ПФР_034-012-008689_034012_СЗВ-М_20170101_2ef6aedc-1c68-4a17-a9f0-cec6b2ec81c7.xml' :)
  (: 'c:\Users\Alexander.Makeev\Downloads\ПФР_071-043-035234_071043_СЗВ-СТАЖ_20180227_3fde2df3-48c9-44e9-b7ba-3c27d8342863.xml' :)
  (: 'c:\Users\Alexander.Makeev\Downloads\RASCHOPS.XML' :)
);
declare variable $applicationName as xs:string := 'POPD';

let $clientRef := random:uuid()

let $docs := $docFiles ! map {
                               'params' : map{ 
                                               'name' : functx:substring-after-last-match(., '[/,\\]'),
                                               'filePath' : .,
                                               'regNumFunction' : function($xml, $afCode) {$xml//*:ЭДПФР/*[local-name() = $afCode][1]/*[local-name() = 'Страхователь' or local-name() = 'Работодатель']/*:РегНомер/text()}
                                              }, 
                               'content' : try {
                                                 doc(file:path-to-uri(.))
                                               } catch * {
                                                 ()
                                               }
                             }

let $ucp := ucp:create-ucp-doc($clientRef, $docs, map{'generatorApplicationName' : $applicationName})

let $summary := (
concat(string-join(($ucp('ucp')/*:УПП/*:ПроверяемыйДокумент/*:Файл/@ИмяФайла),', '),''),
count($ucp('ucp')/*:УПП/*:ПроверочныйМодуль/*:ПроверкаФайлов/*:Файл/*:Результат//*:Проверка//*:КодРезультата[text() >= 30] ),
count($ucp('ucp')/*:УПП/*:ПроверочныйМодуль/*:ПроверкаФайлов/*:Файл/*:Результат//*:Проверка//*:КодРезультата[text() >= 10 and text() < 30 ]),
concat(data($ucp('ucp')/*:УПП/*:ПроверяемыйДокумент/@КодФормы),'')
)

return ($ucp('ucp'), $summary)
