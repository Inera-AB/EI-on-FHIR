# Testning och validering - EI-on-FHIR: FHIR-API för engagemangsindex v0.1.0

## Testning och validering

Exemplen i IG:n visar anrop och svar för varje operation:

| | | |
| :--- | :--- | :--- |
| `$locate` | [Uppslag: anrop](Parameters-LocateRequest.md) | [Uppslag: svar](Parameters-LocateResponse.md) |
| `$changes` | [Ändringsflöde: anrop](Parameters-ChangesRequest.md) | [Ändringsflöde: svar](Parameters-ChangesResponse.md) |
| `$register` | [Registrering: anrop](Parameters-RegisterRequest.md) | [Registrering: svar](Parameters-RegisterResponse.md) |
| `$unregister` | [Avregistrering: anrop](Parameters-UnregisterRequest.md) | [Avregistrering: svar](Parameters-UnregisterResponse.md) |

Exemplen använder testpersonnumret 191212121212 och påhittade HSA-id:n. Tjänsten i exemplen är Fasta kontakter i [1177-on-FHIR](https://github.com/Inera-AB/1177-on-fhir). IG:n har ännu ingen ActorDefinition, så rollens URL `producent-fasta-kontakter` är antagen.

Anrop och svar är `Parameters`, så [HL7 FHIR Validator](https://confluence.hl7.org/display/FHIR/Using+the+FHIR+Validator) kontrollerar dem mot FHIR R5 men inte mot operationens parametrar. En klient utan FHIR-verktyg kan i stället kontrollera sina anrop mot [OpenAPI-beskrivningen](ei-on-fhir-openapi.json), som har samma exempel.

Någon testmiljö för EI-on-FHIR finns inte än.

