# Pekaren - EI-on-FHIR: FHIR-API för engagemangsindex v0.1.0

## Pekaren

En pekare säger att ett källsystem har information om en patient inom en tjänst, och var den hämtas. Den bär inget journalinnehåll. En pekare motsvarar en engagemangspost i EI eller en registrering i EI-on-FHIR:s register, utan sammanslagning.

Pekaren är ingen resurs. Den är en parameter `pointer` med delar (`part`) i operationernas `Parameters`, och delarna definieras i [OperationDefinitions för API:et](api.md).

### Fälten

| | | | |
| :--- | :--- | :--- | :--- |
| `patient` | Identifier | registeredResidentIdentification | Producentens registrering |
| `service` | uri | serviceDomain, till exempel`riv:clinicalprocess:healthcond:description` | Tjänstens IG: ImplementationGuide-resursens canonical URL, som i tjänstekatalogen men utan version |
| `actor` | uri | categorization: vilket kontrakt källan stöder inom domänen | Canonical URL, utan version, för den ActorDefinition i tjänstens IG som endpointen är ansluten med |
| `endpoint` | url | – | Endpointens bas-URL i tjänstekatalogen |
| `logicalAddress` | Identifier | logicalAddress | – |
| `careProvider` | Identifier | Härledd, se nedan | Endpointens vårdgivare i tjänstekatalogen |
| `sourceSystem` | Identifier | sourceSystem | Producentens källsystem |
| `lastUpdated` | instant | mostRecentContent, eller updateTime när den saknas | Producentens registrering |

I ändringsflödet har pekaren dessutom `change`, med koden `added` eller `removed` ur [kodsystemet för ändringar](CodeSystem-IneraPointerChangeCodeSystem.md). I svar på `$locate` utelämnas `patient`, eftersom den redan är given i anropet.

`actor` anges alltid i pekare från EI, och i pekare från registret när tjänstens IG har ActorDefinitions. Hur `service` och `actor` hänger ihop mellan EI och en tjänsts FHIR-IG beskrivs under [Tjänster och aktörer](services-and-actors.md).

### Versioner

Från registret anges `service` och `actor` med ImplementationGuide-resursens respektive ActorDefinitionens canonical URL, som i tjänstekatalogen men utan version, till exempel `https://fhir.inera.se/ig/1177-on-fhir/ImplementationGuide/inera.fhir.1177-on-fhir`. Version hålls utanför indexet: uppdaterar en region sin implementation till en nyare version av IG:n ändras bara endpointens uppgifter i tjänstekatalogen, och regionens pekare behåller sin identitet. Vilka versioner en endpoint stöder får konsumenten från katalogen eller från endpointens CapabilityStatement. Indexet kontrollerar en registrering mot endpointens extensioner `tk-endpoint-payload-profile` och `tk-endpoint-payload-actor`, där en URL utan version matchar alla versioner.

En tjänst kan ha tjänstespecifika skäl att ta med version, till exempel att ny information inte nås via en äldre version, eller tvärtom. Då anger tjänstens IG det, och pekarna har `url|version`. Version ingår då i pekarens identitet, och indexet kontrollerar att endpointen stöder just den versionen. I ett uppslag jämförs URL:en utan version, och anger uppslaget en version utesluts bara pekare med en annan version.

### Platsen avgör protokollet

En pekare har exakt en av `endpoint` och `logicalAddress`. En pekare med `endpoint` hämtas med FHIR från endpointen, i den FHIR-version som tjänstens IG anger. En pekare med `logicalAddress` hämtas med ett tjänstekontrakt i tjänstedomänen via tjänsteplattformen. Det behövs inget eget fält för protokollet.

### När samma källa har båda gränssnitten

En källa som svarar både på tjänstekontraktet och på tjänstens FHIR-IG har en pekare från EI och en från registret. De är två vägar till samma information, inte en dubblett. Pekarna har samma patient, källsystem och vårdgivare, och EI:s kontrakt mappas till registrets IG och ActorDefinition enligt den koppling som IG:n publicerar. Producenten behöver inte ange samma logiska adress som i EI, eftersom indexet härleder vårdgivaren för båda.

* En stödtjänst som kan FHIR, till exempel EHDS-bryggan, väljer pekaren med `endpoint` och hoppar över RIV-TA-anropet.
* Övriga stödtjänster använder pekaren med `logicalAddress`.
* Synken till eHM:s patientindex slår ihop pekare per patient, vårdgivare och källsystem, så de två vägarna ger en uppgift där.

En källa som går över helt från tjänstekontraktet till FHIR registrerar först i registret och slutar sedan med Update i EI. Annars uppstår ett glapp där engagemanget inte syns.

### Härledning av vårdgivaren

Indexet bestämmer vårdgivaren för varje pekare när den läses in, så att varken stödtjänsterna eller synken behöver gå uppåt i HSA själva. Ordningen är:

1. **Från registret:**vårdgivaren för endpointens organisation i tjänstekatalogen.
1. **Från EI, dataController:**om den är en vårdgivare i HSA. dataController är ofta vårdgivarens HSA-id, men sedan migreringen från NPÖ:s index 2015 godtar EI också källsystemets.
1. **Från EI, logicalAddress:**organisationen för den logiska adressen, ofta en vårdenhet, och därifrån uppåt i HSA till vårdgivaren.
1. **Från EI, källsystemet:**ett register över källsystem som bara betjänar en vårdgivare.

Går vårdgivaren inte att bestämma saknar pekaren `careProvider`. Den kommer med i uppslag på patient och tjänst, men inte i ett uppslag avgränsat till vårdgivare, och synken rapporterar den inte.

HSA ändras när verksamheter omorganiseras. Indexet gör därför om härledningen när en organisation byter plats i HSA, och med jämna mellanrum för alla pekare. En pekare som får en ny vårdgivare syns i ändringsflödet som borttagen med den gamla och tillkommen med den nya. Se exemplet [Ändringsflöde: svar](Parameters-ChangesResponse.md).

### Mappning från EI

| | | |
| :--- | :--- | :--- |
| registeredResidentIdentification | `patient` | Personnummer eller samordningsnummer, med systemen`http://electronichealth.se/identifier/personnummer`och`…/samordningsnummer` |
| serviceDomain | `service` | Som den står i EI |
| categorization | `actor` | Som den står i EI |
| logicalAddress | `logicalAddress` | HSA-id |
| sourceSystem | `sourceSystem` | HSA-id |
| dataController | – | Används för att härleda`careProvider`. Indexet sparar värdet så att härledningen kan göras om |
| mostRecentContent | `lastUpdated` | När informationen ändrades hos källsystemet |
| updateTime | `lastUpdated` | När mostRecentContent saknas |
| businessObjectInstanceIdentifier, owner, creationTime | – | Ingår inte i pekaren |
| Borttagen post | `change`=`removed` | Via en borttagslogg i EI, under dess lagringstid |

### Identifierare

EI anger HSA-id med RIV-TA:s OID `1.2.752.129.2.1.4.1`. API:et anger det med systemet `urn:oid:1.2.752.29.4.19`, som HL7 Swedens basprofiler och tjänstekatalogen, och tar emot båda i anrop. Personnummer och samordningsnummer anges med OID:er i EI och med HL7 Swedens URI:er i API:et.

### Tidpunkter

EI:s tidsstämplar saknar tidszon. API:et tolkar dem som svensk tid och anger dem med tidszon, till exempel `2026-11-02T14:30:00+01:00`.

