// Examples use the test personnummer 191212121212 and made-up HSA-ids. The service is
// 1177-on-FHIR (Fasta kontakter). Its ActorDefinition is assumed: the IG has a CapabilityStatement
// producent-fasta-kontakter but no ActorDefinition yet.

// Helpers for the parts of a pointer in an example, inserted under a parameter.
RuleSet: ExUri(name, value)
* part[+].name = "{name}"
* part[=].valueUri = "{value}"

RuleSet: ExHsa(name, value)
* part[+].name = "{name}"
* part[=].valueIdentifier.system = $hsaid
* part[=].valueIdentifier.value = "{value}"

RuleSet: ExPatient
* part[+].name = "patient"
* part[=].valueIdentifier.system = $personnummer
* part[=].valueIdentifier.value = "191212121212"

RuleSet: ExInstant(name, value)
* part[+].name = "{name}"
* part[=].valueInstant = "{value}"

RuleSet: ExChange(value)
* part[+].name = "change"
* part[=].valueCode = #{value}

// The pointer from EI for patient 191212121212: the source system answers GetDiagnosis-like
// contracts in riv:clinicalprocess:healthcond:description at a care unit's logical address.
RuleSet: ExPointerFromEI(careProvider)
* insert ExUri(service, riv:clinicalprocess:healthcond:description)
* insert ExUri(actor, voo)
* insert ExHsa(logicalAddress, SE0000000000-VE02)
* insert ExHsa(careProvider, {careProvider})
* insert ExHsa(sourceSystem, SE0000000000-SYS1)
* insert ExInstant(lastUpdated, 2026-11-02T14:30:00+01:00)

// The pointer from the register: the same source system implements Fasta kontakter in 1177-on-FHIR.
RuleSet: ExPointerFromRegister
* insert ExUri(service, https://fhir.inera.se/ig/1177-on-fhir/ImplementationGuide/inera.fhir.1177-on-fhir)
* insert ExUri(actor, https://fhir.inera.se/ig/1177-on-fhir/ActorDefinition/producent-fasta-kontakter)
* part[+].name = "endpoint"
* part[=].valueUrl = "https://fhir.vg01.example.org/fhir"
* insert ExHsa(careProvider, SE0000000000-VG01)
* insert ExHsa(sourceSystem, SE0000000000-SYS1)
* insert ExInstant(lastUpdated, 2026-11-12T09:40:00+01:00)

Instance: LocateRequest
InstanceOf: Parameters
Title: "Uppslag: anrop"
Description: "EHDS-bryggan slår upp var det finns information om patienten hos vårdgivaren SE0000000000-VG01, för alla tjänster. POST [base]/$locate med detta i kroppen."
Usage: #example
* parameter[+].name = "patient"
* parameter[=].valueIdentifier.system = $personnummer
* parameter[=].valueIdentifier.value = "191212121212"
* parameter[+].name = "careProvider"
* parameter[=].valueIdentifier.system = $hsaid
* parameter[=].valueIdentifier.value = "SE0000000000-VG01"

Instance: LocateResponse
InstanceOf: Parameters
Title: "Uppslag: svar"
Description: "Två pekare för patienten hos vårdgivaren. Den första kommer från EI och hämtas med RIV-TA via vårdenhetens logiska adress; indexet har härlett vårdgivaren ur den. Den andra kommer från registret och hämtas med FHIR från endpointen. Tjänsten är Fasta kontakter i 1177-on-FHIR. IG:n har ännu ingen ActorDefinition, så rollens URL är antagen."
Usage: #example
* parameter[+].name = "pointer"
* parameter[=]
  * insert ExPointerFromEI(SE0000000000-VG01)
* parameter[+].name = "pointer"
* parameter[=]
  * insert ExPointerFromRegister

Instance: ChangesRequest
InstanceOf: Parameters
Title: "Ändringsflöde: anrop"
Description: "Synktjänsten hämtar ändringar sedan förra anropet. POST [base]/$changes med detta i kroppen."
Usage: #example
* parameter[+].name = "cursor"
* parameter[=].valueString = "c-000184467"
* parameter[+].name = "count"
* parameter[=].valueInteger = 500

Instance: ChangesResponse
InstanceOf: Parameters
Title: "Ändringsflöde: svar"
Description: "Tre ändringar. Vårdenheten SE0000000000-VE02 har flyttats till vårdgivaren SE0000000000-VG02 i HSA, så EI-pekaren kommer som borttagen med den gamla vårdgivaren och tillkommen med den nya. Dessutom har en FHIR-producent registrerat en pekare. Synktjänsten är ikapp, eftersom more är false."
Usage: #example
* parameter[+].name = "pointer"
* parameter[=]
  * insert ExChange(removed)
  * insert ExPatient
  * insert ExPointerFromEI(SE0000000000-VG01)
* parameter[+].name = "pointer"
* parameter[=]
  * insert ExChange(added)
  * insert ExPatient
  * insert ExPointerFromEI(SE0000000000-VG02)
* parameter[+].name = "pointer"
* parameter[=]
  * insert ExChange(added)
  * insert ExPatient
  * insert ExPointerFromRegister
* parameter[+].name = "cursor"
* parameter[=].valueString = "c-000184470"
* parameter[+].name = "more"
* parameter[=].valueBoolean = false

Instance: RegisterRequest
InstanceOf: Parameters
Title: "Registrering: anrop"
Description: "Källsystemet SE0000000000-SYS1 registrerar att det har information om patientens fasta kontakter. Endpointen är ansluten med rollen i actor i tjänstekatalogen. POST [base]/$register med detta i kroppen. Tjänsten är Fasta kontakter i 1177-on-FHIR. IG:n har ännu ingen ActorDefinition, så rollens URL är antagen."
Usage: #example
* parameter[+].name = "patient"
* parameter[=].valueIdentifier.system = $personnummer
* parameter[=].valueIdentifier.value = "191212121212"
* parameter[+].name = "service"
* parameter[=].valueUri = "https://fhir.inera.se/ig/1177-on-fhir/ImplementationGuide/inera.fhir.1177-on-fhir"
* parameter[+].name = "actor"
* parameter[=].valueUri = "https://fhir.inera.se/ig/1177-on-fhir/ActorDefinition/producent-fasta-kontakter"
* parameter[+].name = "endpoint"
* parameter[=].valueUrl = "https://fhir.vg01.example.org/fhir"
* parameter[+].name = "sourceSystem"
* parameter[=].valueIdentifier.system = $hsaid
* parameter[=].valueIdentifier.value = "SE0000000000-SYS1"
* parameter[+].name = "lastUpdated"
* parameter[=].valueInstant = "2026-11-12T09:40:00+01:00"

Instance: RegisterResponse
InstanceOf: Parameters
Title: "Registrering: svar"
Description: "Pekaren som den har sparats. Indexet har hämtat vårdgivaren från endpointens organisation i tjänstekatalogen."
Usage: #example
* parameter[+].name = "pointer"
* parameter[=]
  * insert ExPatient
  * insert ExPointerFromRegister

Instance: UnregisterRequest
InstanceOf: Parameters
Title: "Avregistrering: anrop"
Description: "Källsystemet har inte längre information om patientens fasta kontakter. POST [base]/$unregister med detta i kroppen."
Usage: #example
* parameter[+].name = "patient"
* parameter[=].valueIdentifier.system = $personnummer
* parameter[=].valueIdentifier.value = "191212121212"
* parameter[+].name = "service"
* parameter[=].valueUri = "https://fhir.inera.se/ig/1177-on-fhir/ImplementationGuide/inera.fhir.1177-on-fhir"
* parameter[+].name = "actor"
* parameter[=].valueUri = "https://fhir.inera.se/ig/1177-on-fhir/ActorDefinition/producent-fasta-kontakter"
* parameter[+].name = "endpoint"
* parameter[=].valueUrl = "https://fhir.vg01.example.org/fhir"

Instance: UnregisterResponse
InstanceOf: Parameters
Title: "Avregistrering: svar"
Description: "Pekaren togs bort, och syns som borttagen i ändringsflödet."
Usage: #example
* parameter[+].name = "removed"
* parameter[=].valueBoolean = true
