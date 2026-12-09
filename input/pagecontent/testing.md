Exemplen i IG:n visar anrop och svar för varje operation:

| Operation | Anrop | Svar |
|---|---|---|
| `$locate` | [Uppslag: anrop](Parameters-LocateRequest.html) | [Uppslag: svar](Parameters-LocateResponse.html) |
| `$changes` | [Ändringsflöde: anrop](Parameters-ChangesRequest.html) | [Ändringsflöde: svar](Parameters-ChangesResponse.html) |
| `$register` | [Registrering: anrop](Parameters-RegisterRequest.html) | [Registrering: svar](Parameters-RegisterResponse.html) |
| `$unregister` | [Avregistrering: anrop](Parameters-UnregisterRequest.html) | [Avregistrering: svar](Parameters-UnregisterResponse.html) |
{:.grid}

Exemplen använder testpersonnumret 191212121212 och påhittade HSA-id:n. Fasta kontakters IG-URL och ActorDefinition i exemplen är illustrativa, eftersom tjänstens IG inte är publicerad.

Anrop och svar är `Parameters`, så [HL7 FHIR Validator](https://confluence.hl7.org/display/FHIR/Using+the+FHIR+Validator) kontrollerar dem mot FHIR R5 men inte mot operationens parametrar. En klient utan FHIR-verktyg kan i stället kontrollera sina anrop mot [OpenAPI-beskrivningen](ei-on-fhir-openapi.json), som har samma exempel.

Någon testmiljö för EI-on-FHIR finns inte än.
