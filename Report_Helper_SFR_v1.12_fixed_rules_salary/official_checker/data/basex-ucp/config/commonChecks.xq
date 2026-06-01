module namespace local = "commonChecks";

declare variable $local:commonChecks as map(*) := 

map {
  
  'well-formed' : map {
    '../checks/well-formed.xq' : true()
  },
  
  'xsd-check' : map {
    '../checks/xsd.xq' : true()
  },
  
  'filename' : map {
    '../checks/filename.xq' : true()
  },
  
  'encoding' : map {
    '../checks/encoding.xq' : true()
  }
};