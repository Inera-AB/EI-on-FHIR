# Registrering: $register - EI-on-FHIR: FHIR-API för engagemangsindex v0.1.0

## OperationDefinition: Registrering: $register 



## Resource Content

```json
{
  "resourceType" : "OperationDefinition",
  "id" : "register",
  "url" : "https://fhir.inera.se/ig/engagementindex/OperationDefinition/register",
  "version" : "0.1.0",
  "name" : "Register",
  "title" : "Registrering",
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
  "description" : "En FHIR-producent registrerar att dess källsystem har information om en patient inom en tjänst, och var den hämtas. Pekaren sparas i EI-on-FHIR:s register. En pekare identifieras av patient, service, actor och endpoint: finns den redan uppdateras den, annars skapas den.",
  "jurisdiction" : [{
    "coding" : [{
      "system" : "urn:iso:std:iso:3166",
      "code" : "SE",
      "display" : "Sweden"
    }]
  }],
  "affectsState" : true,
  "code" : "register",
  "comment" : "Indexet kontrollerar att sourceSystem är det källsystem som klienten är registrerad för, att endpointen finns i tjänstekatalogen eller en federationsmedlemskatalog, att den stöder IG:n i service enligt extensionen https://fhir.inera.se/ig/tjanstekatalog/StructureDefinition/tk-endpoint-payload-profile på Endpoint.payload, och att den är ansluten med rollen i actor. Katalogen anger rollerna med extensionen https://fhir.inera.se/ig/tjanstekatalog/StructureDefinition/tk-endpoint-payload-actor på Endpoint.payload, med rollens canonical URL och version som värde. En URL utan version i service och actor matchar alla versioner som endpointen anger, så en registrering behöver inte göras om när endpointen går över till en nyare version. actor krävs när tjänstens IG har ActorDefinitions. Vårdgivaren hämtas från endpointens organisation i katalogen. En registrering som bryter mot en kontroll avvisas med 422 Unprocessable Entity. Indexet kan också fylla registret genom att prenumerera hos producenten, vilket ger samma pekare.",
  "system" : true,
  "type" : false,
  "instance" : false,
  "parameter" : [{
    "name" : "patient",
    "use" : "in",
    "min" : 1,
    "max" : "1",
    "documentation" : "Patientens personnummer eller samordningsnummer.",
    "type" : "Identifier"
  },
  {
    "name" : "service",
    "use" : "in",
    "min" : 1,
    "max" : "1",
    "documentation" : "Tjänstens IG: ImplementationGuide-resursens canonical URL, utan version om inte tjänstens IG kräver den.",
    "type" : "uri"
  },
  {
    "name" : "actor",
    "use" : "in",
    "min" : 0,
    "max" : "1",
    "documentation" : "Canonical URL, utan version om inte tjänstens IG kräver den, för den ActorDefinition i tjänstens IG som endpointen är ansluten med. Krävs när tjänstens IG har ActorDefinitions.",
    "type" : "uri"
  },
  {
    "name" : "endpoint",
    "use" : "in",
    "min" : 1,
    "max" : "1",
    "documentation" : "Endpointens bas-URL, som den står i katalogen.",
    "type" : "url"
  },
  {
    "name" : "sourceSystem",
    "use" : "in",
    "min" : 1,
    "max" : "1",
    "documentation" : "Källsystemets HSA-id.",
    "type" : "Identifier"
  },
  {
    "name" : "lastUpdated",
    "use" : "in",
    "min" : 1,
    "max" : "1",
    "documentation" : "När informationen hos källan senast ändrades.",
    "type" : "instant"
  },
  {
    "name" : "pointer",
    "use" : "out",
    "min" : 1,
    "max" : "1",
    "documentation" : "Pekaren som den har sparats, med härledd vårdgivare.",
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
