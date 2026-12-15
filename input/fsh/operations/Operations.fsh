// The pointer API: four system-level operations that take and return Parameters.
// A pointer is a tuple, not a resource. See the page Pekaren for the fields and the SAD for
// the decisions behind the design.

Instance: locate
InstanceOf: OperationDefinition
Usage: #definition
Title: "Uppslag: $locate"
* insert IneraInstanceMetadata
* url = "https://fhir.inera.se/ig/engagementindex/OperationDefinition/locate"
* name = "Locate"
* title = "Uppslag"
* kind = #operation
* code = #locate
* system = true
* type = false
* instance = false
* affectsState = false
* description = "Slår upp var det finns information om en patient. Svaret innehåller de pekare från EI och från registret som matchar, avgränsat till tjänst, aktör och vårdgivare när de anges. Anropas med POST, så att patientens identitet bara förs i anropets kropp."
* comment = "Flera värden för samma parameter kombineras med eller, och olika parametrar med och. För kontrakt som finns både i EI och i en FHIR-IG ger ett uppslag med IG och ActorDefinition också EI:s pekare för de kontrakt som IG:ns ConceptMaps mappar dit. Kopplingen går bara från EI till FHIR, så ett uppslag med tjänstedomän och categorization ger bara EI:s pekare. Pekarna behåller sin egen form i svaret. Ett uppslag utan service ger alla pekare för patienten. En pekare utan härledd vårdgivare kommer inte med när careProvider anges."
* insert Param(patient, in, 1, 1, Identifier)
* parameter[=].documentation = "Patientens personnummer eller samordningsnummer, med systemen http://electronichealth.se/identifier/personnummer och http://electronichealth.se/identifier/samordningsnummer."
* insert Param(service, in, 0, *, uri)
* parameter[=].documentation = "Avgränsar till en tjänst: en tjänstedomän i EI eller ImplementationGuide-resursens canonical URL för en tjänsts IG. Jämförs utan version. Anges en version utesluts bara pekare med en annan version."
* insert Param(actor, in, 0, *, uri)
* parameter[=].documentation = "Avgränsar till en aktör inom tjänsten: en categorization i EI eller canonical URL för en ActorDefinition, jämförd på samma sätt som service."
* insert Param(careProvider, in, 0, *, Identifier)
* parameter[=].documentation = "Avgränsar till en vårdgivare, med HSA-id."
* parameter[+].name = #pointer
* parameter[=].use = #out
* parameter[=].min = 0
* parameter[=].max = "*"
* parameter[=].documentation = "En pekare per post i EI eller registrering i registret, utan sammanslagning. Inga pekare betyder att det saknas information för urvalet."
* parameter[=]
  * insert PointerParts

Instance: changes
InstanceOf: OperationDefinition
Usage: #definition
Title: "Ändringsflöde: $changes"
* insert IneraInstanceMetadata
* url = "https://fhir.inera.se/ig/engagementindex/OperationDefinition/changes"
* name = "Changes"
* title = "Ändringsflöde"
* kind = #operation
* code = #changes
* system = true
* type = false
* instance = false
* affectsState = false
* description = "Ett ändringsflöde över alla pekare från EI och registret, för synk till eHM:s patientindex. Utan cursor ger flödet alla aktuella pekare som tillkomna. Med cursor ger det de pekare som har tillkommit eller tagits bort sedan cursorn. Svaret är en sida i flödet med en ny cursor."
* comment = "Grundladdning: klienten anropar utan cursor och fortsätter med den cursor den får tillbaka så länge more är true. Därefter ger samma cursor de ändringar som har skett sedan dess, också de som skedde under grundladdningen. Klienten sparar cursorn först när den har behandlat sidan, så att ett avbrott bara leder till att samma ändringar kommer igen. Behandlingen ska därför vara idempotent. En cursor som är äldre än borttagsloggens lagringstid avvisas med 410 Gone, och klienten gör då en ny grundladdning. När indexet gör om härledningen av vårdgivare och en pekare får ny vårdgivare kommer den som borttagen med den gamla och tillkommen med den nya."
* insert Param(cursor, in, 0, 1, string)
* parameter[=].documentation = "Cursorn från förra svaret. Utelämnas vid grundladdning. Klienten ska inte tolka den."
* insert Param(service, in, 0, *, uri)
* parameter[=].documentation = "Avgränsar till en eller flera tjänster. Klienten ska använda samma avgränsning med en och samma cursor."
* insert Param(count, in, 0, 1, integer)
* parameter[=].documentation = "Högsta antal pekare i svaret. Servern kan ge färre."
* parameter[+].name = #pointer
* parameter[=].use = #out
* parameter[=].min = 0
* parameter[=].max = "*"
* parameter[=].documentation = "En tillkommen eller borttagen pekare, i den ordning ändringarna skedde."
* parameter[=]
  * insert Part(change, out, 1, 1, code)
  * part[=].documentation = "added eller removed."
  * part[=].binding.strength = #required
  * part[=].binding.valueSet = "https://fhir.inera.se/ig/engagementindex/ValueSet/IneraPointerChangeValueSet"
  * insert PointerParts
* insert Param(cursor, out, 1, 1, string)
* parameter[=].documentation = "Cursorn att använda i nästa anrop."
* insert Param(more, out, 1, 1, boolean)
* parameter[=].documentation = "true om det finns fler ändringar att hämta direkt, false när klienten har kommit ikapp."

Instance: register
InstanceOf: OperationDefinition
Usage: #definition
Title: "Registrering: $register"
* insert IneraInstanceMetadata
* url = "https://fhir.inera.se/ig/engagementindex/OperationDefinition/register"
* name = "Register"
* title = "Registrering"
* kind = #operation
* code = #register
* system = true
* type = false
* instance = false
* affectsState = true
* description = "En FHIR-producent registrerar att dess källsystem har information om en patient inom en tjänst, och var den hämtas. Pekaren sparas i EI-on-FHIR:s register. En pekare identifieras av patient, service, actor och endpoint: finns den redan uppdateras den, annars skapas den."
* comment = "Indexet kontrollerar att sourceSystem är det källsystem som klienten är registrerad för, att endpointen finns i tjänstekatalogen eller en federationsmedlemskatalog, att den stöder IG:n i service enligt extensionen https://fhir.inera.se/ig/tjanstekatalog/StructureDefinition/tk-endpoint-payload-profile på Endpoint.payload, och att den är ansluten med rollen i actor. Katalogen anger rollerna med extensionen https://fhir.inera.se/ig/tjanstekatalog/StructureDefinition/tk-endpoint-payload-actor på Endpoint.payload, med rollens canonical URL och version som värde. En URL utan version i service och actor matchar alla versioner som endpointen anger, så en registrering behöver inte göras om när endpointen går över till en nyare version. actor krävs när tjänstens IG har ActorDefinitions. Vårdgivaren hämtas från endpointens organisation i katalogen. En registrering som bryter mot en kontroll avvisas med 422 Unprocessable Entity. Indexet kan också fylla registret genom att prenumerera hos producenten, vilket ger samma pekare."
* insert Param(patient, in, 1, 1, Identifier)
* parameter[=].documentation = "Patientens personnummer eller samordningsnummer."
* insert Param(service, in, 1, 1, uri)
* parameter[=].documentation = "Tjänstens IG: ImplementationGuide-resursens canonical URL, utan version om inte tjänstens IG kräver den."
* insert Param(actor, in, 0, 1, uri)
* parameter[=].documentation = "Canonical URL, utan version om inte tjänstens IG kräver den, för den ActorDefinition i tjänstens IG som endpointen är ansluten med. Krävs när tjänstens IG har ActorDefinitions."
* insert Param(endpoint, in, 1, 1, url)
* parameter[=].documentation = "Endpointens bas-URL, som den står i katalogen."
* insert Param(sourceSystem, in, 1, 1, Identifier)
* parameter[=].documentation = "Källsystemets HSA-id."
* insert Param(lastUpdated, in, 1, 1, instant)
* parameter[=].documentation = "När informationen hos källan senast ändrades."
* parameter[+].name = #pointer
* parameter[=].use = #out
* parameter[=].min = 1
* parameter[=].max = "1"
* parameter[=].documentation = "Pekaren som den har sparats, med härledd vårdgivare."
* parameter[=]
  * insert PointerParts

Instance: unregister
InstanceOf: OperationDefinition
Usage: #definition
Title: "Avregistrering: $unregister"
* insert IneraInstanceMetadata
* url = "https://fhir.inera.se/ig/engagementindex/OperationDefinition/unregister"
* name = "Unregister"
* title = "Avregistrering"
* kind = #operation
* code = #unregister
* system = true
* type = false
* instance = false
* affectsState = true
* description = "En FHIR-producent tar bort en av sina pekare ur registret, när källan inte längre har information om patienten inom tjänsten. Pekaren syns som borttagen i ändringsflödet."
* comment = "Pekaren identifieras som i $register. Producenten kan bara ta bort pekare för sitt eget källsystem. Anropet är idempotent: finns ingen sådan pekare blir svaret removed = false. Pekare från EI kan inte tas bort via API:et."
* insert Param(patient, in, 1, 1, Identifier)
* parameter[=].documentation = "Patientens personnummer eller samordningsnummer."
* insert Param(service, in, 1, 1, uri)
* parameter[=].documentation = "Tjänstens IG: ImplementationGuide-resursens canonical URL, utan version om inte tjänstens IG kräver den."
* insert Param(actor, in, 0, 1, uri)
* parameter[=].documentation = "Canonical URL för ActorDefinitionen, om pekaren har en."
* insert Param(endpoint, in, 1, 1, url)
* parameter[=].documentation = "Endpointens bas-URL."
* insert Param(removed, out, 1, 1, boolean)
* parameter[=].documentation = "true om en pekare togs bort, false om det inte fanns någon."
