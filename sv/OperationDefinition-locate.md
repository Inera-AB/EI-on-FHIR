# Uppslag: $locate - EI-on-FHIR: FHIR-API för engagemangsindex v0.1.0

## OperationDefinition: Uppslag: $locate 



## Resource Content

```json
{
  "resourceType" : "OperationDefinition",
  "id" : "locate",
  "url" : "https://fhir.inera.se/ig/engagementindex/OperationDefinition/locate",
  "version" : "0.1.0",
  "name" : "Locate",
  "title" : "Uppslag",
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
  "description" : "Slår upp var det finns information om en patient. Svaret innehåller de pekare från EI och från registret som matchar, avgränsat till tjänst, aktör och vårdgivare när de anges. Anropas med POST, så att patientens identitet bara förs i anropets kropp.",
  "jurisdiction" : [{
    "coding" : [{
      "system" : "urn:iso:std:iso:3166",
      "code" : "SE",
      "display" : "Sweden"
    }]
  }],
  "affectsState" : false,
  "code" : "locate",
  "comment" : "Flera värden för samma parameter kombineras med eller, och olika parametrar med och. För kontrakt som finns både i EI och i en FHIR-IG ger ett uppslag med IG och ActorDefinition också EI:s pekare för de kontrakt som IG:ns ConceptMaps mappar dit. Kopplingen går bara från EI till FHIR, så ett uppslag med tjänstedomän och categorization ger bara EI:s pekare. Pekarna behåller sin egen form i svaret. Ett uppslag utan service ger alla pekare för patienten. En pekare utan härledd vårdgivare kommer inte med när careProvider anges.",
  "system" : true,
  "type" : false,
  "instance" : false,
  "parameter" : [{
    "name" : "patient",
    "use" : "in",
    "min" : 1,
    "max" : "1",
    "documentation" : "Patientens personnummer eller samordningsnummer, med systemen http://electronichealth.se/identifier/personnummer och http://electronichealth.se/identifier/samordningsnummer.",
    "type" : "Identifier"
  },
  {
    "name" : "service",
    "use" : "in",
    "min" : 0,
    "max" : "*",
    "documentation" : "Avgränsar till en tjänst: en tjänstedomän i EI eller ImplementationGuide-resursens canonical URL för en tjänsts IG. Jämförs utan version. Anges en version utesluts bara pekare med en annan version.",
    "type" : "uri"
  },
  {
    "name" : "actor",
    "use" : "in",
    "min" : 0,
    "max" : "*",
    "documentation" : "Avgränsar till en aktör inom tjänsten: en categorization i EI eller canonical URL för en ActorDefinition, jämförd på samma sätt som service.",
    "type" : "uri"
  },
  {
    "name" : "careProvider",
    "use" : "in",
    "min" : 0,
    "max" : "*",
    "documentation" : "Avgränsar till en vårdgivare, med HSA-id.",
    "type" : "Identifier"
  },
  {
    "name" : "pointer",
    "use" : "out",
    "min" : 0,
    "max" : "*",
    "documentation" : "En pekare per post i EI eller registrering i registret, utan sammanslagning. Inga pekare betyder att det saknas information för urvalet.",
    "part" : [{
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
  }]
}

```
