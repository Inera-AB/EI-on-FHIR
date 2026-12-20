# Avregistrering: anrop - EI-on-FHIR: FHIR-API för engagemangsindex v0.1.0

## Exempel Parameters: Avregistrering: anrop



## Resource Content

```json
{
  "resourceType" : "Parameters",
  "id" : "UnregisterRequest",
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
  }]
}

```
