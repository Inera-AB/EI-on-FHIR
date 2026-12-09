Instance: IneraEngagementIndexServer
InstanceOf: CapabilityStatement
Usage: #definition
Title: "EI-on-FHIR server"
* insert IneraInstanceMetadata
* url = "https://fhir.inera.se/ig/engagementindex/CapabilityStatement/IneraEngagementIndexServer"
* name = "IneraEngagementIndexServer"
* description = "Krav på EI-on-FHIR som server: pekar-API:t med uppslag, ändringsflöde, registrering och avregistrering. Alla operationer anropas med POST och tar emot och returnerar Parameters. API:et har inga resurser."
* kind = #requirements
* fhirVersion = #5.0.0
* format[0] = #json
* implementationGuide = "https://fhir.inera.se/ig/engagementindex/ImplementationGuide/inera.ei.engagementindex"

* rest[0].mode = #server
* rest[0].documentation = "Pekar-API ovanpå engagemangsindex, för Ineras interna stödtjänster, synktjänsten och FHIR-producenter. Pekare från EI är skrivskyddade; FHIR-producenter skriver bara i EI-on-FHIR:s register. Varje anrop autentiseras som ett system och loggas. Se sidan Säkerhet och loggning. Operationerna anropas med POST på systemnivå och tar emot Parameters i anropets kropp, aldrig i URL:en."
* rest[0].security.description = "SMART Backend Services med systembehörigheter och tre klientroller: stödtjänst ($locate), synktjänst ($locate och $changes) och producent ($register och $unregister för sitt eget källsystem)."
* rest[0]
  * insert Operation(locate, https://fhir.inera.se/ig/engagementindex/OperationDefinition/locate, SHALL)
  * insert Operation(changes, https://fhir.inera.se/ig/engagementindex/OperationDefinition/changes, SHALL)
  * insert Operation(register, https://fhir.inera.se/ig/engagementindex/OperationDefinition/register, SHALL)
  * insert Operation(unregister, https://fhir.inera.se/ig/engagementindex/OperationDefinition/unregister, SHALL)
