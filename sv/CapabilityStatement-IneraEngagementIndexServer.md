# EI-on-FHIR server - EI-on-FHIR: FHIR-API för engagemangsindex v0.1.0

## CapabilityStatement: EI-on-FHIR server 

 [Rå OpenAPI-Swagger-definitionsfil](../IneraEngagementIndexServer.openapi.json) | [Ladda ner](../IneraEngagementIndexServer.openapi.json) 



## Resource Content

```json
{
  "resourceType" : "CapabilityStatement",
  "id" : "IneraEngagementIndexServer",
  "url" : "https://fhir.inera.se/ig/engagementindex/CapabilityStatement/IneraEngagementIndexServer",
  "version" : "0.1.0",
  "name" : "IneraEngagementIndexServer",
  "title" : "EI-on-FHIR server",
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
  "description" : "Krav på EI-on-FHIR som server: pekar-API:t med uppslag, ändringsflöde, registrering och avregistrering. Alla operationer anropas med POST och tar emot och returnerar Parameters. API:et har inga resurser.",
  "jurisdiction" : [{
    "coding" : [{
      "system" : "urn:iso:std:iso:3166",
      "code" : "SE",
      "display" : "Sweden"
    }]
  }],
  "kind" : "requirements",
  "fhirVersion" : "5.0.0",
  "format" : ["json"],
  "rest" : [{
    "mode" : "server",
    "documentation" : "Pekar-API ovanpå engagemangsindex, för Ineras interna stödtjänster, synktjänsten och FHIR-producenter. Pekare från EI är skrivskyddade; FHIR-producenter skriver bara i EI-on-FHIR:s register. Varje anrop autentiseras som ett system och loggas. Se sidan Säkerhet och loggning. Operationerna anropas med POST på systemnivå och tar emot Parameters i anropets kropp, aldrig i URL:en.",
    "security" : {
      "description" : "SMART Backend Services med systembehörigheter och tre klientroller: stödtjänst ($locate), synktjänst ($locate och $changes) och producent ($register och $unregister för sitt eget källsystem)."
    },
    "operation" : [{
      "extension" : [{
        "url" : "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation",
        "valueCode" : "SHALL"
      }],
      "name" : "locate",
      "definition" : "https://fhir.inera.se/ig/engagementindex/OperationDefinition/locate"
    },
    {
      "extension" : [{
        "url" : "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation",
        "valueCode" : "SHALL"
      }],
      "name" : "changes",
      "definition" : "https://fhir.inera.se/ig/engagementindex/OperationDefinition/changes"
    },
    {
      "extension" : [{
        "url" : "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation",
        "valueCode" : "SHALL"
      }],
      "name" : "register",
      "definition" : "https://fhir.inera.se/ig/engagementindex/OperationDefinition/register"
    },
    {
      "extension" : [{
        "url" : "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation",
        "valueCode" : "SHALL"
      }],
      "name" : "unregister",
      "definition" : "https://fhir.inera.se/ig/engagementindex/OperationDefinition/unregister"
    }]
  }]
}

```
