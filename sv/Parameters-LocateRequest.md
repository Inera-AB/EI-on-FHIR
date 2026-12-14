# Uppslag: anrop - EI-on-FHIR: FHIR-API för engagemangsindex v0.1.0

## Exempel Parameters: Uppslag: anrop



## Resource Content

```json
{
  "resourceType" : "Parameters",
  "id" : "LocateRequest",
  "parameter" : [{
    "name" : "patient",
    "valueIdentifier" : {
      "system" : "http://electronichealth.se/identifier/personnummer",
      "value" : "191212121212"
    }
  },
  {
    "name" : "careProvider",
    "valueIdentifier" : {
      "system" : "urn:oid:1.2.752.29.4.19",
      "value" : "SE0000000000-VG01"
    }
  }]
}

```
