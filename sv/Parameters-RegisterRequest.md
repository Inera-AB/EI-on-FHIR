# Registrering: anrop - EI-on-FHIR: FHIR-API för engagemangsindex v0.1.0

## Exempel Parameters: Registrering: anrop



## Resource Content

```json
{
  "resourceType" : "Parameters",
  "id" : "RegisterRequest",
  "parameter" : [{
    "name" : "patient",
    "valueIdentifier" : {
      "system" : "http://electronichealth.se/identifier/personnummer",
      "value" : "191212121212"
    }
  },
  {
    "name" : "service",
    "valueUri" : "https://fhir.inera.se/ig/1177-on-fhir/ImplementationGuide/inera.fhir.1177-on-fhir"
  },
  {
    "name" : "actor",
    "valueUri" : "https://fhir.inera.se/ig/1177-on-fhir/ActorDefinition/producent-fasta-kontakter"
  },
  {
    "name" : "endpoint",
    "valueUrl" : "https://fhir.vg01.example.org/fhir"
  },
  {
    "name" : "sourceSystem",
    "valueIdentifier" : {
      "system" : "urn:oid:1.2.752.29.4.19",
      "value" : "SE0000000000-SYS1"
    }
  },
  {
    "name" : "lastUpdated",
    "valueInstant" : "2026-11-12T09:40:00+01:00"
  }]
}

```
