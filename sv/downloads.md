# Nedladdningar - EI-on-FHIR: FHIR-API för engagemangsindex v0.1.0

## Nedladdningar

Följande nedladdningar är tillgängliga för denna Implementation Guide.

### Fullständigt IG-paket

Det fullständiga npm-paketet för denna IG, för användning med FHIR-validatorn och andra verktyg:

* [Paket (tgz)](https://fhir.inera.se/ig/engagementindex/package.tgz)

### OpenAPI

En OpenAPI 3-beskrivning av API:et, med exempel på anrop och svar, för tjänster utan FHIR-verktyg:

* [ei-on-fhir-openapi.json](ei-on-fhir-openapi.json)

Beskrivningen genereras från OperationDefinitions och exemplen i IG:n, så den följer specifikationen.

> **Använd inte IG Publishers OpenAPI-fil.** IG Publisher genererar också en OpenAPI-beskrivning av CapabilityStatement, `IneraEngagementIndexServer.openapi.json`, som publiceras med IG:n och ligger i IG-paketet under `openapi/`. Den beskriver inte EI-on-FHIR rätt:
* Den anger GET för `$locate` och `$changes`, eftersom de inte ändrar tillstånd. API:et tar bara emot POST, så att patientens identitet aldrig hamnar i en URL.
* Den saknar operationernas parametrar och exempel.
IG Publisher väljer GET för varje operation som inte ändrar tillstånd, och den kan inte fås att skriva POST utan att OperationDefinitions felaktigt anger att ett uppslag ändrar tillstånd. Därför publicerar IG:n en egen beskrivning.

Se [Testning och validering](testing.md) för hur exemplen kan användas.

