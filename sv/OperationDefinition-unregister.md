# Avregistrering: $unregister - EI-on-FHIR: FHIR-API för engagemangsindex v0.1.0

## OperationDefinition: Avregistrering: $unregister 



## Resource Content

```json
{
  "resourceType" : "OperationDefinition",
  "id" : "unregister",
  "url" : "https://fhir.inera.se/ig/engagementindex/OperationDefinition/unregister",
  "version" : "0.1.0",
  "name" : "Unregister",
  "title" : "Avregistrering",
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
  "description" : "En FHIR-producent tar bort en av sina pekare ur registret, när källan inte längre har information om patienten inom tjänsten. Pekaren syns som borttagen i ändringsflödet.",
  "jurisdiction" : [{
    "coding" : [{
      "system" : "urn:iso:std:iso:3166",
      "code" : "SE",
      "display" : "Sweden"
    }]
  }],
  "affectsState" : true,
  "code" : "unregister",
  "comment" : "Pekaren identifieras som i $register. Producenten kan bara ta bort pekare för sitt eget källsystem. Anropet är idempotent: finns ingen sådan pekare blir svaret removed = false. Pekare från EI kan inte tas bort via API:et.",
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
    "documentation" : "Canonical URL för ActorDefinitionen, om pekaren har en.",
    "type" : "uri"
  },
  {
    "name" : "endpoint",
    "use" : "in",
    "min" : 1,
    "max" : "1",
    "documentation" : "Endpointens bas-URL.",
    "type" : "url"
  },
  {
    "name" : "removed",
    "use" : "out",
    "min" : 1,
    "max" : "1",
    "documentation" : "true om en pekare togs bort, false om det inte fanns någon.",
    "type" : "boolean"
  }]
}

```
