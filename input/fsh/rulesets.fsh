// Metadata shared by the IG's CodeSystems and ValueSets.
// The metadata identifier is kept the same as the name/id, per Inera's profiling guidance.
// The version is left out so that it follows the IG version in sushi-config.yaml.
RuleSet: IneraMetadata(id)
* ^status = #draft
* ^experimental = false
* ^identifier.value = "{id}"
// Update on every material change to the artifact.
* ^date = "2026-12-09"
* ^publisher = "Inera AB"
* ^contact.name = "Inera AB"
* ^contact.telecom.system = #url
* ^contact.telecom.value = "https://www.inera.se"
* ^jurisdiction = urn:iso:std:iso:3166#SE "Sweden"

// The same metadata for definitional instances (OperationDefinition, CapabilityStatement),
// to which this IG gives no identifier.
RuleSet: IneraInstanceMetadata
* status = #draft
* experimental = false
* date = "2026-12-09"
* publisher = "Inera AB"
* contact.name = "Inera AB"
* contact.telecom.system = #url
* contact.telecom.value = "https://www.inera.se"
* jurisdiction = urn:iso:std:iso:3166#SE "Sweden"

// OperationDefinition helpers. Param adds a top-level parameter, Part adds a part to the
// parameter or part in context. Documentation is set with a separate rule after the insert.
RuleSet: Param(name, use, min, max, type)
* parameter[+].name = #{name}
* parameter[=].use = #{use}
* parameter[=].min = {min}
* parameter[=].max = "{max}"
* parameter[=].type = #{type}

RuleSet: Part(name, use, min, max, type)
* part[+].name = #{name}
* part[=].use = #{use}
* part[=].min = {min}
* part[=].max = "{max}"
* part[=].type = #{type}

// The parts of a pointer in an operation's output. $changes adds the part change.
RuleSet: PointerParts
* insert Part(patient, out, 0, 1, Identifier)
* part[=].documentation = "Patientens personnummer eller samordningsnummer. Utelämnas i svar på $locate, där patienten redan är given."
* insert Part(service, out, 1, 1, uri)
* part[=].documentation = "Tjänsten. Från EI tjänstedomänen (serviceDomain), till exempel riv:clinicalprocess:healthcond:description. Från registret tjänstens IG: ImplementationGuide-resursens canonical URL, utan version om inte tjänstens IG kräver den."
* insert Part(actor, out, 0, 1, uri)
* part[=].documentation = "Vad källan stöder inom tjänsten. Från EI categorization, alltså vilket kontrakt källan stöder inom domänen. Från registret canonical URL, utan version om inte tjänstens IG kräver den, för den ActorDefinition i tjänstens IG som källan är ansluten med. Anges alltid från EI, och från registret när tjänstens IG har ActorDefinitions."
* insert Part(endpoint, out, 0, 1, url)
* part[=].documentation = "FHIR-endpointens bas-URL, som den står i tjänstekatalogen. En pekare har exakt en av endpoint och logicalAddress, och platsen avgör protokollet: endpoint hämtas med FHIR."
* insert Part(logicalAddress, out, 0, 1, Identifier)
* part[=].documentation = "Logisk adress (HSA-id) för anrop med RIV-TA via tjänsteplattformen. En pekare har exakt en av endpoint och logicalAddress."
* insert Part(careProvider, out, 0, 1, Identifier)
* part[=].documentation = "Vårdgivarens HSA-id, härlett av indexet. Saknas när vårdgivaren inte går att härleda."
* insert Part(sourceSystem, out, 1, 1, Identifier)
* part[=].documentation = "Källsystemets HSA-id."
* insert Part(lastUpdated, out, 1, 1, instant)
* part[=].documentation = "När informationen hos källan senast ändrades, med tidszon. Från EI mostRecentContent, eller updateTime när den saknas."

// CapabilityStatement helper, inserted under a rest path.
RuleSet: Operation(name, definition, level)
* operation[+].name = "{name}"
* operation[=].definition = "{definition}"
* operation[=].extension[0].url = $expectation
* operation[=].extension[0].valueCode = #{level}
