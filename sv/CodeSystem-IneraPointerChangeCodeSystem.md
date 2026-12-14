# Kodsystem för ändringar av pekare - EI-on-FHIR: FHIR-API för engagemangsindex v0.1.0

## CodeSystem: Kodsystem för ändringar av pekare 

Detta kodsystem refereras i definitionen av följande värdemängder:

* [Ändringar av pekare](ValueSet-IneraPointerChangeValueSet.md)

-------

 [Beskrivning av ovanstående tabell(er)](http://build.fhir.org/ig/FHIR/ig-guidance/readingIgs.html#terminology). 



## Resource Content

```json
{
  "resourceType" : "CodeSystem",
  "id" : "IneraPointerChangeCodeSystem",
  "url" : "https://fhir.inera.se/ig/engagementindex/CodeSystem/IneraPointerChangeCodeSystem",
  "identifier" : [{
    "value" : "IneraPointerChangeCodeSystem"
  }],
  "version" : "0.1.0",
  "name" : "IneraPointerChangeCodeSystem",
  "title" : "Kodsystem för ändringar av pekare",
  "status" : "draft",
  "experimental" : false,
  "date" : "2026-12-09",
  "publisher" : "Inera AB",
  "contact" : [{
    "name" : "Inera AB",
    "telecom" : [{
      "system" : "url",
      "value" : "https://www.inera.se"
    }]
  }],
  "description" : "Hur en pekare har ändrats, i ändringsflödet från $changes.",
  "jurisdiction" : [{
    "coding" : [{
      "system" : "urn:iso:std:iso:3166",
      "code" : "SE",
      "display" : "Sweden"
    }]
  }],
  "caseSensitive" : true,
  "content" : "complete",
  "count" : 2,
  "concept" : [{
    "code" : "added",
    "display" : "Tillkommen",
    "definition" : "Pekaren har tillkommit, eller fått ny vårdgivare när härledningen gjorts om."
  },
  {
    "code" : "removed",
    "display" : "Borttagen",
    "definition" : "Pekaren har tagits bort, eller fått ny vårdgivare när härledningen gjorts om. En borttagen pekare har samma värden som när den tillkom."
  }]
}

```
