# Ändringar av pekare - EI-on-FHIR: FHIR-API för engagemangsindex v0.1.0

## ValueSet: Ändringar av pekare 

 **References** 

Denna värdemängd används inte här; den kan användas på andra ställen (t.ex. specifikationer och/eller implementationer som använder detta innehåll)

### Logisk definition (CLD)

 

### Expansion

-------

 [Beskrivning av ovanstående tabell(er)](http://build.fhir.org/ig/FHIR/ig-guidance/readingIgs.html#terminology). 



## Resource Content

```json
{
  "resourceType" : "ValueSet",
  "id" : "IneraPointerChangeValueSet",
  "url" : "https://fhir.inera.se/ig/engagementindex/ValueSet/IneraPointerChangeValueSet",
  "identifier" : [{
    "value" : "IneraPointerChangeValueSet"
  }],
  "version" : "0.1.0",
  "name" : "IneraPointerChangeValueSet",
  "title" : "Ändringar av pekare",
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
  "description" : "Alla koder i kodsystemet för ändringar av pekare.",
  "jurisdiction" : [{
    "coding" : [{
      "system" : "urn:iso:std:iso:3166",
      "code" : "SE",
      "display" : "Sweden"
    }]
  }],
  "compose" : {
    "include" : [{
      "system" : "https://fhir.inera.se/ig/engagementindex/CodeSystem/IneraPointerChangeCodeSystem"
    }]
  }
}

```
