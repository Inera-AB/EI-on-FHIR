# Ändringsflöde: $changes - EI-on-FHIR: FHIR-API för engagemangsindex v0.1.0

## OperationDefinition: Ändringsflöde: $changes 



## Resource Content

```json
{
  "resourceType" : "OperationDefinition",
  "id" : "changes",
  "url" : "https://fhir.inera.se/ig/engagementindex/OperationDefinition/changes",
  "version" : "0.1.0",
  "name" : "Changes",
  "title" : "Ändringsflöde",
  "status" : "draft",
  "kind" : "operation",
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
  "description" : "Ett ändringsflöde över alla pekare från EI och registret, för synk till eHM:s patientindex. Utan cursor ger flödet alla aktuella pekare som tillkomna. Med cursor ger det de pekare som har tillkommit eller tagits bort sedan cursorn. Svaret är en sida i flödet med en ny cursor.",
  "jurisdiction" : [{
    "coding" : [{
      "system" : "urn:iso:std:iso:3166",
      "code" : "SE",
      "display" : "Sweden"
    }]
  }],
  "affectsState" : false,
  "code" : "changes",
  "comment" : "Grundladdning: klienten anropar utan cursor och fortsätter med den cursor den får tillbaka så länge more är true. Därefter ger samma cursor de ändringar som har skett sedan dess, också de som skedde under grundladdningen. Klienten sparar cursorn först när den har behandlat sidan, så att ett avbrott bara leder till att samma ändringar kommer igen. Behandlingen ska därför vara idempotent. En cursor som är äldre än borttagsloggens lagringstid avvisas med 410 Gone, och klienten gör då en ny grundladdning. När indexet gör om härledningen av vårdgivare och en pekare får ny vårdgivare kommer den som borttagen med den gamla och tillkommen med den nya.",
  "system" : true,
  "type" : false,
  "instance" : false,
  "parameter" : [{
    "name" : "cursor",
    "use" : "in",
    "min" : 0,
    "max" : "1",
    "documentation" : "Cursorn från förra svaret. Utelämnas vid grundladdning. Klienten ska inte tolka den.",
    "type" : "string"
  },
  {
    "name" : "service",
    "use" : "in",
    "min" : 0,
    "max" : "*",
    "documentation" : "Avgränsar till en eller flera tjänster. Klienten ska använda samma avgränsning med en och samma cursor.",
    "type" : "uri"
  },
  {
    "name" : "count",
    "use" : "in",
    "min" : 0,
    "max" : "1",
    "documentation" : "Högsta antal pekare i svaret. Servern kan ge färre.",
    "type" : "integer"
  },
  {
    "name" : "pointer",
    "use" : "out",
    "min" : 0,
    "max" : "*",
    "documentation" : "En tillkommen eller borttagen pekare, i den ordning ändringarna skedde.",
    "part" : [{
      "name" : "change",
      "use" : "out",
      "min" : 1,
      "max" : "1",
      "documentation" : "added eller removed.",
      "type" : "code",
      "binding" : {
        "strength" : "required",
        "valueSet" : "https://fhir.inera.se/ig/engagementindex/ValueSet/IneraPointerChangeValueSet"
      }
    },
    {
      "name" : "patient",
      "use" : "out",
      "min" : 0,
      "max" : "1",
      "documentation" : "Patientens personnummer eller samordningsnummer. Utelämnas i svar på $locate, där patienten redan är given.",
      "type" : "Identifier"
    },
    {
      "name" : "service",
      "use" : "out",
      "min" : 1,
      "max" : "1",
      "documentation" : "Tjänsten. Från EI tjänstedomänen (serviceDomain), till exempel riv:clinicalprocess:healthcond:description. Från registret tjänstens IG: ImplementationGuide-resursens canonical URL, utan version om inte tjänstens IG kräver den.",
      "type" : "uri"
    },
    {
      "name" : "actor",
      "use" : "out",
      "min" : 0,
      "max" : "1",
      "documentation" : "Vad källan stöder inom tjänsten. Från EI categorization, alltså vilket kontrakt källan stöder inom domänen. Från registret canonical URL, utan version om inte tjänstens IG kräver den, för den ActorDefinition i tjänstens IG som källan är ansluten med. Anges alltid från EI, och från registret när tjänstens IG har ActorDefinitions.",
      "type" : "uri"
    },
    {
      "name" : "endpoint",
      "use" : "out",
      "min" : 0,
      "max" : "1",
      "documentation" : "FHIR-endpointens bas-URL, som den står i tjänstekatalogen. En pekare har exakt en av endpoint och logicalAddress, och platsen avgör protokollet: endpoint hämtas med FHIR.",
      "type" : "url"
    },
    {
      "name" : "logicalAddress",
      "use" : "out",
      "min" : 0,
      "max" : "1",
      "documentation" : "Logisk adress (HSA-id) för anrop med RIV-TA via tjänsteplattformen. En pekare har exakt en av endpoint och logicalAddress.",
      "type" : "Identifier"
    },
    {
      "name" : "careProvider",
      "use" : "out",
      "min" : 0,
      "max" : "1",
      "documentation" : "Vårdgivarens HSA-id, härlett av indexet. Saknas när vårdgivaren inte går att härleda.",
      "type" : "Identifier"
    },
    {
      "name" : "sourceSystem",
      "use" : "out",
      "min" : 1,
      "max" : "1",
      "documentation" : "Källsystemets HSA-id.",
      "type" : "Identifier"
    },
    {
      "name" : "lastUpdated",
      "use" : "out",
      "min" : 1,
      "max" : "1",
      "documentation" : "När informationen hos källan senast ändrades, med tidszon. Från EI mostRecentContent, eller updateTime när den saknas.",
      "type" : "instant"
    }]
  },
  {
    "name" : "cursor",
    "use" : "out",
    "min" : 1,
    "max" : "1",
    "documentation" : "Cursorn att använda i nästa anrop.",
    "type" : "string"
  },
  {
    "name" : "more",
    "use" : "out",
    "min" : 1,
    "max" : "1",
    "documentation" : "true om det finns fler ändringar att hämta direkt, false när klienten har kommit ikapp.",
    "type" : "boolean"
  }]
}

```
