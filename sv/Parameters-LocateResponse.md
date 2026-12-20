# Uppslag: svar - EI-on-FHIR: FHIR-API för engagemangsindex v0.1.0

## Exempel Parameters: Uppslag: svar



## Resource Content

```json
{
  "resourceType" : "Parameters",
  "id" : "LocateResponse",
  "parameter" : [{
    "name" : "pointer",
    "part" : [{
      "name" : "service",
      "valueUri" : "riv:clinicalprocess:healthcond:description"
    },
    {
      "name" : "actor",
      "valueUri" : "voo"
    },
    {
      "name" : "logicalAddress",
      "valueIdentifier" : {
        "system" : "urn:oid:1.2.752.29.4.19",
        "value" : "SE0000000000-VE02"
      }
    },
    {
      "name" : "careProvider",
      "valueIdentifier" : {
        "system" : "urn:oid:1.2.752.29.4.19",
        "value" : "SE0000000000-VG01"
      }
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
      "valueInstant" : "2026-11-02T14:30:00+01:00"
    }]
  },
  {
    "name" : "pointer",
    "part" : [{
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
      "name" : "careProvider",
      "valueIdentifier" : {
        "system" : "urn:oid:1.2.752.29.4.19",
        "value" : "SE0000000000-VG01"
      }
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
  }]
}

```
