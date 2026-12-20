# SAD: EI-on-FHIR

Utkast 0.5 · 2026-12-20

EI-on-FHIR är ett litet pekar-API ovanpå det nationella engagemangsindexet (EI). Det svarar på var det finns information om en patient: hos vilken endpoint eller logisk adress, inom vilken tjänst, hos vilken vårdgivare och när den senast ändrades. Det har tre användningsfall:

1. EHDS-bryggan och andra interna stödtjänster kontrollerar var det finns information innan de anropar en källa.
2. En synktjänst förser eHM:s patientindex (PDI) med uppgifter om hos vilka vårdgivare en patient har information.
3. Källor som implementerar en tjänste-IG i stället för tjänstekontraktet, till exempel Fasta kontakter i 1177-on-FHIR, registrerar sina engagemang så att de syns på samma sätt som EI:s.

För EHDS-bryggan hänger användningsfall 1 och 2 ihop. Externa konsumenter når bryggans FHIR-yta per vårdgivare bara via eHM:s nationella datainfrastruktur (NDI): PDI, som synktjänsten fyller ur EI, pekar ut vårdgivaren, och NTK pekar ut bryggans endpoint för informationsmängden. Bryggan slår sedan upp i EI-on-FHIR vilka logiska adresser hos vårdgivaren som har något, och anropar dem. Bryggan är alltså bara konsument av EI-on-FHIR. Den registrerar inga pekare och publicerar inga egna ActorDefinitions.

API:et bär bara pekare. Det som gäller en endpoint, som adress, organisation och vilka tjänster den stöder, finns i tjänstekatalogen och i endpointens CapabilityStatement. Förebilden är NHS Englands National Record Locator (NRL) i vad indexet gör, men inte i hur det uttrycks: pekarna är inga `DocumentReference`, utan tupler som FHIR-operationer tar emot och returnerar (beslut D3).

IG:n i repot specificerar API:et: OperationDefinitions för operationerna, exempel på anrop och svar, och en OpenAPI-beskrivning.

## 1. Omfattning

| Ingår | Ingår inte |
|---|---|
| Användningsfall 1: uppslag för EHDS-bryggan och andra interna stödtjänster | Ändringar i hur källor som implementerar tjänstekontrakten registrerar i EI (Update, ProcessNotification) |
| Användningsfall 2: ändringsflöde för synk till eHM:s patientindex | eHM:s API för patientindexet |
| Användningsfall 3: ett eget register där FHIR-producenter registrerar engagemang | Åtkomst för vårdpersonal och invånare, till exempel via NPÖ eller 1177. Patientåtkomst via 1177 är en trolig utökning, se nedan |
| Härledning av vårdgivare för varje pekare | Notiser till konsumenter om ändrade pekare (kan läggas till senare, D8) |
| Synktjänsten som konsument av API:et | Hämtning av journalinformation från källorna |

Den tidigare, bredare visionen för ett FHIR-baserat index, med flera försörjningssätt, åtkomstkontroll per användare och juridiska frågor, finns kvar på branchen [`arkiv/fhir-ei-vision`](https://github.com/Inera-AB/EI-on-FHIR/tree/arkiv/fhir-ei-vision) och ligger utanför den här lösningen.

**Trolig utökning: patientåtkomst.** Det är troligt att 1177 kommer att vilja använda indexet för att dynamiskt anpassa invånarens upplevelse efter vilka uppgifter som finns om hen, till exempel genom att bara visa de vårdgivare och informationsmängder där det finns något. Utökningen ingår inte i den här versionen, men lösningen ska inte stänga den. Hur den skulle fungera beskrivs i avsnitt 12, och vad den kräver i avsnitt 15 och 17.

## 2. Krav

### Funktionella krav

| Id | Krav | Användningsfall |
|---|---|---|
| F1 | En stödtjänst kan slå upp var det finns information om en patient, avgränsat till tjänst, aktör inom tjänsten och vårdgivare | 1 |
| F2 | Varje pekare säger hur informationen hämtas: med RIV-TA och logisk adress, eller med FHIR och endpoint | 1, 3 |
| F3 | Varje pekare anger vårdgivaren, även när EI bara har en vårdenhets eller ett systems HSA-id | 1, 2 |
| F4 | Synktjänsten kan hämta alla pekare, och därefter alla som tillkommit eller tagits bort sedan förra hämtningen | 2 |
| F5 | Varje pekare innehåller det som behövs för patientindexet: patient, vårdgivare och källsystem | 2 |
| F6 | En FHIR-producent kan registrera och avregistrera sina egna pekare | 3 |
| F7 | Pekare från EI och från registret kommer i samma uppslag och samma ändringsflöde | 1, 2, 3 |
| F8 | API:et kan användas av tjänster utan FHIR-stöd, och patientens identitet förs aldrig i en URL | 1, 2, 3 |
| F9 | En pekare från registret tas bara emot om endpointen är ansluten med den roll pekaren anger, enligt tjänstekatalogen eller en federationsmedlemskatalog | 3 |

### Kvalitetskrav

| Egenskap | Krav |
|---|---|
| Overhead | Ett svar bär bara pekarna, inga hela resurser |
| Svarstid, användningsfall 1 | Ett uppslag ska inte märkbart förlänga stödtjänstens anrop. Målvärde fastställs med EHDS-bryggan |
| Aktualitet, användningsfall 2 | En ändring i EI ska nå synktjänsten inom ett synkintervall. Intervallet fastställs med eHM |
| Tillgänglighet | Minst som EI:s FindContent |
| Last på EI | API:et får inte påverka EI:s förmåga att ta emot Update och svara på FindContent |
| Säkerhet | Bara registrerade systemklienter. Varje anrop loggas |
| Förvaltningsbarhet | Ingen kopia av EI att hålla i synk |

## 3. Förutsättningar och begränsningar

- EI är källan och förändras så lite som möjligt. Källor som implementerar tjänstekontrakten registrerar som i dag.
- Informationen i EI används i dag bara för att hitta vart ett anrop ska gå, och EI prövar inte spärr. Användningsfall 1 håller sig inom det. Användningsfall 2 är ett nytt ändamål och förutsätter vårdgivarnas uppdrag.
- En engagemangspost i EI anger tjänsten med serviceDomain, och med categorization vilket kontrakt källan stöder inom domänen, till exempel GetDiagnosis. I FHIR motsvaras tjänsten av en IG, identifierad med ImplementationGuide-resursens canonical URL som i tjänstekatalogen, och det kontrakt källan stöder av en ActorDefinition. En IG kan ha en ActorDefinition per profil, eller gruppera profiler i roller när de har inbördes beroenden. För tjänster som bara finns som FHIR-IG är roller utgångspunkten (avsnitt 8).
- EI:s logiska adress är en organisations HSA-id, ofta en vårdenhet. Vårdgivaren får man genom att gå uppåt i HSA. EI:s dataController är ofta vårdgivarens HSA-id, men kan sedan 2015 vara källsystemets.
- eHM:s patientindex innehåller patient, vårdgivarens organisationsnummer, journalsystem och kontaktuppgifter enligt promemorian S2026/01360. API:et för det är inte specificerat än.
- Tjänstekatalogen och övriga delar av samverkansinfrastrukturen använder FHIR R5. EHDS-bryggan och EU:s Health Data API (EURIDICE) använder FHIR R4.
- EHDS-bryggans FHIR-yta per vårdgivare ska bara kunna nås via eHM:s NDI. Bryggans endpoints registreras i NTK med de informationsmängder de stöder, och vårdgivarna finns i PDI genom synken. Bryggan konsumerar EI-on-FHIR och har ingen egen roll i indexet.
- För vissa informationsmängder, till exempel Fasta kontakter i 1177-on-FHIR, kan en vårdgivare välja att implementera tjänste-IG:n i stället för tjänstekontraktet. En sådan källa registrerar inte i EI, och en vårdgivare kan ha källor av båda slagen.

## 4. Systemkontext

```mermaid
flowchart LR
  KS[Källsystem med tjänstekontrakt] -- "Update (RIV-TA)" --> EIDB
  subgraph EI [Nationellt engagemangsindex]
    EIDB[(EI-databas)]
    API[EI-on-FHIR]
    REG[(Register för FHIR-producenter)]
    API -- läser --> EIDB
    API -- läser och skriver --> REG
  end
  FP[FHIR-producent] -- "$register, $unregister" --> API
  BRY[EHDS-bryggan och andra stödtjänster] -- "$locate" --> API
  BRY -- "FHIR till endpointen" --> FP
  BRY -- "RIV-TA med logisk adress" --> NTJP[Tjänsteplattformen]
  NTJP --> KS
  SYNC[Synktjänst] -- "$changes" --> API
  SYNC -- "organisationsnummer" --> HSA
  SYNC -- "rapporterar" --> NDI[eHM:s NDI: PDI och NTK]
  EXT[Externa konsumenter, till exempel via EHDS] -- "vilka vårdgivare och endpoints" --> NDI
  EXT -- "FHIR per vårdgivare" --> BRY
  BRY -. "registrerad i NTK" .-> NDI
  API -- "härleder vårdgivare" --> HSA[HSA och tjänstekatalogen]
  AUTH[Auktoriseringstjänst] -. token .-> BRY
  AUTH -. token .-> SYNC
  AUTH -. token .-> FP
```

| System | Roll |
|---|---|
| Källsystem med tjänstekontrakt | Registrerar engagemangsposter i EI med Update, som i dag |
| FHIR-producent | Implementerar en tjänsts FHIR-IG och registrerar sina pekare i EI-on-FHIR:s register |
| Nationellt engagemangsindex | Källan för pekare från källsystem med tjänstekontrakt. EI-on-FHIR är ett nytt gränssnitt i det |
| EHDS-bryggan och andra stödtjänster | Slår upp var det finns information, och hämtar med RIV-TA eller FHIR enligt pekaren. Bryggan nås av externa konsumenter via NDI och har ingen egen roll i indexet |
| Externa konsumenter | Till exempel tjänster inom EHDS. Hittar vårdgivare i PDI och bryggans endpoint i NTK, och anropar bryggan |
| Synktjänst | Läser ändringsflödet och fyller eHM:s patientindex |
| HSA och tjänstekatalogen | Ger vårdgivaren för en organisation, vårdgivarens organisationsnummer och vårdgivarnas FHIR-endpoints |
| eHM:s NDI | PDI tar emot uppgifter om vårdgivare från synktjänsten. NTK listar bryggans FHIR-ytor per vårdgivare och vilka informationsmängder de stöder |
| Auktoriseringstjänst | Utfärdar token till systemklienterna |

## 5. Lösningsstrategi

- **Ett nytt gränssnitt i det nationella EI, inte en ny tjänst med egen kopia.** API:et läser EI:s data direkt, och lagringen sker där EI redan får lagra (D2).
- **Ett pekar-API i stället för dokumentresurser.** Tre slags operationer: uppslag (`$locate`), ändringsflöde (`$changes`) och registrering (`$register`, `$unregister`). De tar emot och returnerar korta `Parameters` (D3).
- **Indexet vet var, konsumenten frågar källan vad, för REST-FHIR-baserade informationsförsörjningstjänster.** När källan är ett FHIR-API som konsumenten kan fråga direkt bär pekaren patient, tjänst, plats, vårdgivare, källsystem och tidpunkt. Allt annat om endpointen hämtas ur tjänstekatalogen eller endpointens CapabilityStatement, och vad som finns för patienten frågar konsumenten källan om (avsnitt 9). För tjänstekontrakt via tjänsteplattformen gäller principen inte fullt ut: där anropas varje kontrakt för sig, så pekaren anger som i dag också vilket kontrakt källan har information för (categorization i `actor`).
- **Indexet härleder vårdgivaren, en gång.** Varje pekare får sin vårdgivare när den läses in, så att varken EHDS-bryggan eller synktjänsten behöver gå uppåt i HSA själva (D14).
- **Platsen avgör protokollet.** En pekare med `endpoint` hämtas med FHIR, en med `logicalAddress` med RIV-TA (D12).
- **Borttag syns.** Ändringsflödet visar borttagna pekare, så att synken kan ta bort uppgifter i patientindexet (D5).
- **Eget register för FHIR-producenter.** En källa som implementerar en tjänsts FHIR-IG registrerar i EI-on-FHIR, inte i EI (D11).

Från NRL tar lösningen att indexet bara pekar ut var information finns, aldrig bär innehåll, söks på patientens identitet och informationens typ, och att klienterna är system med behörighet per organisation. Den tar inte NRL:s `DocumentReference`: en indexpost är inget dokument, och en hel resurs per pekare är onödig overhead för tjänster utan FHIR-stöd.

## 6. Pekaren

En pekare är en tupel. Den motsvarar en engagemangspost i EI, eller en registrering i registret.

| Fält | Krav | Från EI | Från registret |
|---|---|---|---|
| `patient` | Krävs | registeredResidentIdentification | Producentens registrering |
| `service` | Krävs | serviceDomain | Tjänste-IG:n, till exempel 1177-on-FHIR: ImplementationGuide-resursens canonical URL, som i tjänstekatalogen men utan version |
| `actor` | Krävs från EI. I registret krävs det när tjänstens IG har roller (avsnitt 8) | categorization: vilket kontrakt källan stöder inom domänen, till exempel GetObservations | Canonical URL, utan version, för den ActorDefinition i tjänste-IG:n som källan uppfyller |
| `endpoint` eller `logicalAddress` | Exakt ett av dem | logicalAddress | Endpoint i tjänstekatalogen |
| `careProvider` | Krävs när den går att härleda | Härledd ur dataController eller logicalAddress via HSA | Endpointens vårdgivare i tjänstekatalogen |
| `sourceSystem` | Krävs | sourceSystem | Producentens källsystem |
| `lastUpdated` | Krävs | mostRecentContent | Producentens registrering |

I ändringsflödet har varje pekare dessutom `change` (`added` eller `removed`). Indexet sparar också EI:s råa dataController och logiska adress, så att härledningen kan göras om.

**Versioner.** Från registret anges `service` och `actor` med ImplementationGuide-resursens respektive ActorDefinitionens canonical URL, som i tjänstekatalogen men utan version. Version hålls utanför indexet: uppdaterar en region sin implementation till en nyare version av IG:n ändras bara endpointens uppgifter i tjänstekatalogen, och regionens pekare behåller sin identitet. Vilka versioner en endpoint stöder får konsumenten från katalogen eller från endpointens CapabilityStatement. Indexet kontrollerar en registrering mot endpointens `tk-endpoint-payload-profile` och `tk-endpoint-payload-actor`, där en URL utan version matchar alla versioner.

**Tjänste-IG, inte domän-IG.** Ineras IG:er är uppdelade i skikt. En tjänste-IG, som [1177-on-FHIR](https://github.com/Inera-AB/1177-on-fhir), väljer vilka profiler tjänsten stöder och beskriver mappningen mot tjänstekontrakt och tjänstens tillämpning av regelverk. Profilerna definieras i den kliniska domän-IG:n [JoL-on-FHIR](https://github.com/Inera-AB/jol-on-fhir) och i [Inera Core](https://github.com/Inera-AB/inera-core). Det är tjänste-IG:n som beskriver vad en källa åtar sig, så det är den som anges i `service` och som har rollerna i `actor`. En domän-IG förekommer inte i pekare.

En tjänst kan ha tjänstespecifika skäl att ta med version, till exempel att ny information inte nås via en äldre version, eller tvärtom. Då anger tjänstens IG det, och pekarna har `url|version`. Version ingår då i pekarens identitet, och indexet kontrollerar att endpointen stöder just den versionen. I ett uppslag jämförs URL:en utan version. Anger uppslaget en version utesluts bara pekare med en annan version.

Ett svar på ett uppslag:

```json
{ "resourceType": "Parameters", "parameter": [
  { "name": "pointer", "part": [
    { "name": "service", "valueUri": "riv:clinicalprocess:healthcond:description" },
    { "name": "actor", "valueUri": "[categorization för GetDiagnosis]" },
    { "name": "logicalAddress", "valueIdentifier": { "system": "urn:oid:1.2.752.29.4.19", "value": "SE0000000000-VE02" } },
    { "name": "careProvider", "valueIdentifier": { "system": "urn:oid:1.2.752.29.4.19", "value": "SE0000000000-VG01" } },
    { "name": "sourceSystem", "valueIdentifier": { "system": "urn:oid:1.2.752.29.4.19", "value": "SE0000000000-SYS1" } },
    { "name": "lastUpdated", "valueInstant": "2026-11-02T14:30:00+01:00" } ] } ] }
```

## 7. Tjänster med både tjänstekontrakt och FHIR-IG

För vissa informationsmängder kan en källa välja mellan tjänstekontraktet och en tjänste-IG, och en vårdgivare kan ha källor av båda slagen. Då finns pekare för samma information från två håll. Från EI anger pekaren tjänstedomänen i `service` och categorization i `actor`. Från registret anger den tjänste-IG:n i `service` och en ActorDefinition i `actor`, båda med canonical URL utan version.

**Kopplingen görs per kontrakt, inte per domän.** En tjänste-IG behöver inte motsvara en tjänstedomän. En IG kan samla kontrakt från flera domäner, och ett enskilt kontrakt kan bli en egen IG. En översättningsnyckel mappar därför varje kontrakt, identifierat med tjänstedomän och categorization, till en ActorDefinition i en IG. Flera kontrakt får mappas till samma ActorDefinition, även från olika domäner, men ett kontrakt mappas till högst en.

**Kopplingen går bara från EI till FHIR.** Vi vill ta med EI in i FHIR, men har inget behov av att gå tillbaka. Därför gör det inget att flera kontrakt mappas till samma ActorDefinition, och att det inte går att avgöra vilket kontrakt en registrering från FHIR motsvarar. Bara kontrakt som finns i båda världarna behöver mappas. Kontrakt som bara finns i EI, och tjänster som bara finns som FHIR-IG, mappas inte (D19).

Kopplingen behövs av två skäl:

- **Ett uppslag i FHIR-form ger också EI:s pekare.** Ett uppslag avgränsat till en IG eller en ActorDefinition ger också EI:s pekare för de kontrakt som mappas dit. Pekarna behåller sin egen form i svaret. Ett uppslag med tjänstedomän och categorization översätts inte, och ger bara EI:s pekare. En stödtjänst som vill ha båda formerna frågar i FHIR-form.
- **Samma källa känns igen.** En källa med båda gränssnitten har två pekare (D13). Indexet mappar EI:s pekare till IG och ActorDefinition, och jämför den med registrets.

Synken till PDI påverkas inte, eftersom den bara aggregerar per vårdgivare och källsystem.

**Ansvar.** Ägaren av tjänste-IG:n publicerar kopplingen i IG:n, för de kontrakt som IG:n tar över. Indexet förvaltar ingen egen mappning, utan läser in den när IG:n publiceras eller ändras. Det avvisar en koppling för ett kontrakt som en annan IG redan mappar.

**Uttryck.** IG:n innehåller:

1. ActorDefinitions för det en källa kan stödja. IG:n väljer granularitet: en per profil, eller en per roll när profilerna hör ihop och en källa alltid stöder dem tillsammans (avsnitt 8).
2. En ConceptMap för varje tjänstedomän som IG:n tar över kontrakt från. Källan är domänens categorization-koder och målet ActorDefinitionernas canonical URL:er utan version. Relationen är `equivalent` när ett kontrakt och en ActorDefinition motsvarar varandra exakt, och `source-is-narrower-than-target` när en ActorDefinition täcker flera kontrakt.

Någon koppling mellan tjänstedomän och IG behövs inte. Vilken IG en ActorDefinition hör till framgår av IG:n, och ett uppslag med bara IG:ns URL ger EI:s pekare för alla kontrakt som IG:ns ConceptMaps mappar.

**Krav.** Ett kontrakt som finns i båda världarna tar inte registret i drift förrän kopplingen är publicerad. En tjänst som bara finns som FHIR-IG behöver ingen ConceptMap, och beskriver sina roller enligt avsnitt 8.

### Exempel: två kontrakt som blir Observation

Exemplet är illustrativt. JoL-on-FHIR har ännu inga profiler för Observation, och 1177-on-FHIR inga roller för dem. Profiler, roller och categorization-koder inom hakparentes är platshållare.

Mätvärden och mödravård hämtas i dag med två tjänstekontrakt i två tjänstedomäner. I FHIR blir båda Observation, men med olika profiler för samma resurs:

| Tjänstekontrakt | Tjänstedomän | categorization | Profil i JoL-on-FHIR | Roll i 1177-on-FHIR |
|---|---|---|---|---|
| GetObservations | `riv:clinicalprocess:healthcond:basic` | `[go]` | Observation enligt `[inera-observation]` | `https://fhir.inera.se/ig/1177-on-fhir/ActorDefinition/[producent-observationer]` |
| GetMaternityMedicalHistory | `riv:clinicalprocess:healthcond:actoutcome` | `[mmh]` | Observation enligt `[inera-maternity-observation]` | `https://fhir.inera.se/ig/1177-on-fhir/ActorDefinition/[producent-modravard]` |

**Resurstypen räcker inte.** Ett kontrakt motsvaras av en profil och en roll, inte av en resurstyp. Att en källa har Observation för patienten säger inte om det är mätvärden eller mödravård, och de flesta källor som har mätvärden har ingen mödravård. Därför mappas varje kontrakt till sin roll, och pekarna hålls isär. Rollens CapabilityStatement anger profilen i `supportedProfile` och en sökparameter som skiljer den från andra profiler på Observation, till exempel `category`.

**En ConceptMap per domän.** Kontrakten kommer från två domäner, så 1177-on-FHIR publicerar två ConceptMaps med en kod var, och båda koderna mappas `equivalent`. En tjänste-IG för NPÖ med en roll för hela IG:n skulle i stället mappa båda kontrakten `source-is-narrower-than-target` till samma roll (se nästa exempel).

En vårdgivare har ett källsystem för mödravård som svarar både på tjänstekontraktet och på 1177-on-FHIR. Indexet har då två pekare för patientens mödravård:

| Fält | Från EI | Från registret |
|---|---|---|
| `service` | `riv:clinicalprocess:healthcond:actoutcome` | `https://fhir.inera.se/ig/1177-on-fhir/ImplementationGuide/inera.fhir.1177-on-fhir` |
| `actor` | `[mmh]` | `https://fhir.inera.se/ig/1177-on-fhir/ActorDefinition/[producent-modravard]` |
| Plats | `logicalAddress` SE0000000000-VE02 | `endpoint` https://fhir.vg01.example.org/fhir |
| `careProvider` | SE0000000000-VG01, härledd ur den logiska adressen | SE0000000000-VG01, från tjänstekatalogen |
| `sourceSystem` | SE0000000000-SYS1 | SE0000000000-SYS1 |

Med kopplingen ser indexet att båda gäller samma kontrakt, vårdgivare och källsystem. Ett uppslag med 1177-on-FHIR och rollen för mödravård ger båda pekarna, och en stödtjänst som kan FHIR väljer den med `endpoint`. Utan kopplingen ger samma uppslag bara registrets pekare. Ett uppslag med bara 1177-on-FHIR:s URL ger EI:s pekare för båda kontrakten, och för andra kontrakt som IG:ns ConceptMaps mappar. Ett uppslag med tjänstedomänen och `[mmh]` ger bara EI:s pekare, eftersom kopplingen bara går från EI till FHIR.

### Exempel: en IG som samlar kontrakt från flera domäner

Exemplet är illustrativt. Antag en tjänste-IG för NPÖ, motsvarande 1177-on-FHIR, med en roll som täcker hela IG:n (avsnitt 9), och att den tar över kontrakt från flera tjänstedomäner, till exempel diagnoser, läkemedel och journalanteckningar. IG:n publicerar då en ConceptMap per domän, och varje kontrakt som finns i båda världarna mappas `source-is-narrower-than-target` till samma roll. Ett uppslag med IG:ns URL ger registrets pekare och EI:s pekare för alla dessa kontrakt. Att rollen inte kan översättas tillbaka till ett enskilt kontrakt spelar ingen roll, eftersom ingen konsument behöver gå från FHIR till EI. Omvänt kan ett enskilt kontrakt bli en egen IG, med en ConceptMap som har en enda kod.

## 8. Renodlade FHIR-tjänster: roller i stället för profiler

**Arvet från tjänstekontrakten.** I RIV-TA är tjänstekontraktet det en källa ansluts med. En tjänstedomän består av flera kontrakt, till exempel GetDiagnosis och GetCareDocumentation, och en källa ansluts ett kontrakt i taget, med vägval per kontrakt och logisk adress i tjänsteadresseringskatalogen (TAK). EI:s categorization följer samma indelning och anger i praktiken kontraktet.

Flyttar man den indelningen rakt över till FHIR blir det en categorization, eller en ActorDefinition, per profil. Det passar dåligt av tre skäl:

- **En profil är inget gränssnitt.** En profil beskriver hur en resurs ser ut, inte vilka anrop källan svarar på. Det en källa åtar sig är en helhet av profiler, interaktioner, sökparametrar och operationer. I FHIR beskrivs den helheten i ett CapabilityStatement.
- **Profilerna hänger ihop.** En resurs refererar ofta till andra, till exempel en vårdkontakt till en roll, en person och en organisation. En konsument som får en pekare för en profil vet inte om källan också svarar på de resurser som profilen refererar till.
- **Fler pekare utan mer information.** Med en pekare per profil får indexet flera pekare för samma patient och källa, och konsumenten får själv sätta ihop dem till något den kan använda.

**Roller i stället.** För en tjänst som bara finns som FHIR-IG låter vi därför inte varje profil vara en egen categorization. Tjänstens IG beskriver i stället sammansatta roller, med en ActorDefinition per roll. En roll är det en konsument behöver kunna lita på tillsammans: vilka profiler källan lämnar, vilka interaktioner och sökningar den stöder, och vilka refererade resurser den svarar på. ActorDefinitionen pekar med `capabilities` ut ett CapabilityStatement som uttrycker detta. En roll per profil går fortfarande att välja när profilerna verkligen är oberoende av varandra. Tjänsten har ingen categorization och ingen ConceptMap, och pekarens `actor` är rollens canonical URL.

**Verifierbar anslutning.** Med roller blir det som står i pekaren samma sak som det endpointen ansluts med. Då går det att verifiera att systemet är anslutet med rollen, på ett av två sätt:

- **I en centralt kurerad tjänstekatalog.** Endpointen ansluts med en eller flera roller efter en anslutningsprocess, till exempel test mot rollens CapabilityStatement. Katalogens förvaltare för in rollerna på endpointen.
- **I en federationsmedlemskatalog.** Varje medlem publicerar sina endpoints och vilka roller de har. Federationen ansvarar för vilka som är medlemmar och för vad medlemmarna får intyga.

Indexet tar bara emot en registrering om endpointen har rollen i `actor` i katalogen. Det gäller också pekare som indexet hämtar genom att prenumerera hos producenten. Tas rollen bort från endpointen i katalogen, tar indexet bort endpointens pekare för rollen, och de syns som `removed` i ändringsflödet, på samma sätt som när härledningen av vårdgivare görs om. Det motsvarar vägvalet i TAK för tjänstekontrakt, men kontrollen görs när pekaren skapas. En pekare betyder då både att källan har information om patienten och att den är ansluten för att lämna ut den med rollen. Konsumenten behöver inte läsa endpointens CapabilityStatement för att veta vad källan kan. Endpointens CapabilityStatement kan ändå ange rollens CapabilityStatement i `instantiates`, så att källans egen uppgift och katalogens går att stämma av mot varandra.

Endpoint i R5 har inget element för en ActorDefinition. Tjänstekatalogen anger därför rollerna med extensionen `tk-endpoint-payload-actor` på `Endpoint.payload`, bredvid den extension som anger IG:n, med en förekomst per roll ([tjänstekatalogens PR #20](https://github.com/Inera-AB/tjanstekatalog/pull/20)). Värdet är rollens canonical URL med version (`url|version`). För R4-IG:er som beskriver sina aktörer med CapabilityStatement kan värdet vara ett sådant. Indexet söker med katalogens sökparameter `actor` på Endpoint, där en URL utan version matchar alla versioner. En federationsmedlemskatalog använder samma extension, så att indexet kan kontrollera rollen på samma sätt oavsett katalog.

### Exempel: Fasta kontakter i 1177-on-FHIR

1177-on-FHIR:s CapabilityStatement för [producenter av fasta kontakter](https://github.com/Inera-AB/1177-on-fhir/blob/main/input/fsh/CapabilityStatement.fsh) beskriver en roll. IG:n har ännu ingen ActorDefinition, och exemplet antar en med samma id som CapabilityStatement.

| | En ActorDefinition per profil | En ActorDefinition per roll |
|---|---|---|
| ActorDefinition | En för Fast kontakt (`inera-care-manager`) och en för Team (`inera-managing-team`), båda profiler på CareTeam i JoL-on-FHIR | `producent-fasta-kontakter` |
| Vad källan åtar sig | Lämnar CareTeam enligt en profil | Svarar på sökning på CareTeam enligt båda profilerna och på läsning av de PractitionerRole, Practitioner, Organization och Patient som de refererar till, och lämnar följesedlar (Provenance) |
| Pekare per patient och källa | Upp till två | En |
| Vad konsumenten vet | Att källan har resurser enligt en viss profil. En pekare för Team säger lite utan den fasta kontakt som nås via teamet | Att källan kan besvara hela frågan om patientens fasta kontakter |
| Vad katalogen kan verifiera | Stöd för en profil, utan de refererade resurserna | Att endpointen är ansluten med rollen, efter test mot rollens CapabilityStatement |

Tjänstekatalogen har endpointen `https://fhir.vg01.example.org/fhir` för vårdgivaren SE0000000000-VG01, som anger IG:n `https://fhir.inera.se/ig/1177-on-fhir/ImplementationGuide/inera.fhir.1177-on-fhir|0.1.0` i `tk-endpoint-payload-profile` och rollen `https://fhir.inera.se/ig/1177-on-fhir/ActorDefinition/producent-fasta-kontakter|0.1.0` i `tk-endpoint-payload-actor`. En registrering med rollens URL utan version i `actor` och den endpointen tas emot, och den behöver inte göras om när endpointen går över till en nyare version. En registrering med en roll som endpointen inte är ansluten med avvisas, och det gör också en registrering från en endpoint som inte finns i katalogen.

## 9. Tjänster som hämtar allt: indexet vet var, källan vet vad

Vissa konsumenter, som NPÖ och 1177 Journalen, vill hämta allt om en patient från varje källa som har något. I dag frågar de EI per tjänstedomän och categorization, eftersom varje tjänstekontrakt anropas för sig via tjänsteplattformen. Att indexet vet vilka kontrakt det finns information för sparar då ett anrop per kontrakt och källa som inte har något.

För en FHIR-tjänst av det slaget, till exempel en tjänste-IG för NPÖ, behöver indexet inte hålla reda på vilka informationsmängder det finns information för hos en viss patient. Konsumenten behöver veta två saker:

1. **Var det finns något om patienten.** Det är indexets uppgift: en pekare per patient, källa och tjänst, där `actor` är en roll som täcker hela tjänstens IG, till exempel källa för NPÖ.
2. **Att källan stöder tjänstens IG.** Det säger rollen, och anslutningen med rollen är verifierad i tjänstekatalogen (avsnitt 8).

Vad som finns för patienten frågar konsumenten källan om. Det finns tre sätt, från det grövsta till det mest precisa:

- **Tjänstekatalogen** anger vilken IG och roll endpointen stöder, och rollens CapabilityStatement vilka resurstyper och sökningar det innebär. Det säger vad källan kan lämna, inte vad den har för patienten.
- **Capability discovery.** Endpointens eget CapabilityStatement (`/metadata`) anger vad just den källan stöder, och kan ange rollens CapabilityStatement i `instantiates`. Det är samma mönster som i EU:s Health Data API (EURIDICE).
- **En riktad fråga till källan** om vad som finns för patienten, per resurstyp. En `batch` med en sökning per resurstyp och `_summary=count` ger antalet träffar för varje resurstyp i ett anrop. En sökning utan träffar är billig i ett FHIR-API, eftersom den går mot ett index på patient. Sökningarna ligger i anropets kropp, så patientens identitet hamnar inte i en URL.

```json
{ "resourceType": "Bundle", "type": "batch", "entry": [
  { "request": { "method": "GET", "url": "Condition?patient:identifier=http://electronichealth.se/identifier/personnummer|191212121212&_summary=count" } },
  { "request": { "method": "GET", "url": "MedicationStatement?patient:identifier=http://electronichealth.se/identifier/personnummer|191212121212&_summary=count" } },
  { "request": { "method": "GET", "url": "DocumentReference?patient:identifier=http://electronichealth.se/identifier/personnummer|191212121212&_summary=count" } } ] }
```

Svaret är en `batch-response` med en `searchset` per sökning, där `total` är antalet träffar. Konsumenten hämtar sedan de resurstyper som har något. Källan prövar sin åtkomstkontroll också på den riktade frågan, så antalet avser det konsumenten får se.

Konsekvenserna är:

- **Färre pekare.** En pekare per patient, källa och tjänst, i stället för en per informationsmängd. Pekaren ändras bara när källan får sin första eller förlorar sin sista information om patienten inom tjänsten, inte när en ny informationsmängd tillkommer.
- **Inget som kan bli inaktuellt.** Indexet kan inte säga emot källan om vilka informationsmängder som har innehåll, eftersom det bara svarar på var. Det är principen i avsnitt 5: indexet vet var, konsumenten frågar källan vad.
- **Samma uppdelning som i NDI.** PDI anger bara vårdgivare och journalsystem per patient, och NTK vilka informationsmängder en endpoint stöder, inte vilka som har innehåll för en viss patient.
- **Krav på rollen.** Rollen ska kräva sökning per patient på alla resurstyper i IG:n, och `batch` med `_summary=count`, så att konsumenten kan lita på den riktade frågan. Har IG:n flera profiler på samma resurstyp, som mätvärden och mödravård på Observation (avsnitt 7), räknar en sökning per resurstyp alla tillsammans, och rollen behöver också ange en sökparameter som skiljer dem åt.

En finare indelning i roller behövs när källor stöder olika delar av en IG, eller när konsumenter bara vill ha en informationsmängd och de flesta källor saknar den, så att en riktad fråga per källa blir för dyr. Då beskriver IG:n flera roller enligt avsnitt 8. Pekare från EI behåller categorization, eftersom tjänstekontrakten anropas ett i taget.

## 10. API

| Operation | Anrop | Användningsfall | Indata | Utdata |
|---|---|---|---|---|
| Uppslag | `POST [base]/$locate` | 1 | `patient`, och valfritt `service`, `actor`, `careProvider` | Pekarna som matchar |
| Ändringsflöde | `POST [base]/$changes` | 2 | `cursor` (utelämnad: alla pekare), valfritt `service` | Pekare med `change`, och en ny `cursor`. Sidindelat |
| Registrering | `POST [base]/$register` | 3 | En pekare med `endpoint` | Pekaren skapas, eller uppdateras om producenten redan har en med samma patient, tjänst, aktör och endpoint |
| Avregistrering | `POST [base]/$unregister` | 3 | Patient, tjänst, aktör och endpoint | Pekaren tas bort och syns som `removed` i ändringsflödet |

- **POST överallt.** Patientens personnummer förs bara i anropets kropp, aldrig i en URL som hamnar i loggar hos proxyer.
- **Utan FHIR-stöd.** Indata och utdata är `Parameters`, alltså JSON med namn och värden. IG:n publicerar också en OpenAPI-beskrivning, så att tjänster utan FHIR-verktyg kan anropa API:et.
- **Från FHIR-producenter som stöder prenumeration** kan indexet i stället fylla registret själv, genom att prenumerera på tjänstens topic hos producentens endpoint. Det ger samma pekare som `$register`.
- **Uppslag utan `service`** ger alla pekare för patienten. Det passar konsumenter som NPÖ och 1177 Journalen, som vill hämta allt om en patient och frågar källan vad den har (avsnitt 9).

## 11. Byggblock

```mermaid
flowchart TB
  subgraph APIB [EI-on-FHIR]
    OP[Operations-API]
    AC[Åtkomst och logg]
    TB[Tupelbyggare]
    CP[Vårdgivarhärledning]
    RD[EI-läsadapter]
    CH[Ändringsflöde]
    VAL[Validering av registreringar]
    REG[(Register för FHIR-producenter)]
  end
  subgraph EIB [Nationellt EI]
    DB[(Engagemangsposter)]
    TL[(Borttagslogg)]
  end
  OP --> AC
  OP --> TB
  OP --> CH
  OP --> VAL
  VAL --> REG
  TB --> RD
  TB --> REG
  TB --> CP
  CH --> RD
  CH --> REG
  RD --> DB
  RD --> TL
```

| Byggblock | Ansvar |
|---|---|
| Operations-API | `$locate`, `$changes`, `$register` och `$unregister`, och CapabilityStatement och OpenAPI-beskrivning |
| Åtkomst och logg | Validerar token, avgör klientroll och loggar varje anrop |
| Tupelbyggare | Gör om en EI-post eller en registrering till en pekare: OID till URI, tidsstämplar med tidszon |
| Vårdgivarhärledning | Bestämmer vårdgivaren för varje pekare, sparar den och gör om härledningen när HSA ändras. Se avsnitt 13 |
| EI-läsadapter | Frågar EI:s databas eller en läsreplika. Uppslagen motsvarar FindContent, plus läsning per uppdateringstid för ändringsflödet |
| Ändringsflöde | Håller en löpande ordning över tillkomna och borttagna pekare från EI och registret, med en cursor per klient |
| Borttagslogg | Nytt i EI: sparar varje borttagen post med tidpunkt och rensar efter lagringstiden |
| Register för FHIR-producenter | EI-on-FHIR:s eget datalager för pekare från FHIR-producenter |
| Validering av registreringar | Kontrollerar att källsystemet är klientens eget, att endpointen finns i tjänstekatalogen eller federationsmedlemskatalogen, att den stöder IG:n i `service` och är ansluten med rollen i `actor`, och vilken vårdgivare den hör till. Tar bort pekare vars roll har tagits bort från endpointen i katalogen |

Synktjänsten är en egen komponent med tre delar: en läsare som håller reda på sin cursor i ändringsflödet, en aggregering per patient, vårdgivare och källsystem med eget tillstånd, och en klient mot eHM:s patientindex. Organisationsnumret hämtar den från vårdgivarens post i HSA eller tjänstekatalogen.

## 12. Körtidsvy

### Användningsfall 1: EHDS-bryggan kontrollerar att det finns information

```mermaid
sequenceDiagram
  participant B as EHDS-bryggan
  participant A as EI-on-FHIR
  participant E as EI-databas och register
  participant T as Källan
  B->>A: POST $locate (patient, service, careProvider)
  A->>A: Validera token och klientroll
  A->>E: Läs pekare för patient, tjänst och vårdgivare
  E-->>A: Pekare
  A->>A: Logga
  A-->>B: Parameters med pekare
  alt Pekare med logicalAddress
    B->>T: RIV-TA-anrop via tjänsteplattformen
  else Pekare med endpoint
    B->>T: FHIR-anrop till endpointen
  else Inga pekare
    B->>B: Inget anrop till källan
  end
```

Anropet till bryggan kommer från en extern konsument som har hittat vårdgivaren i PDI och bryggans endpoint i NTK. EHDS-bryggan arbetar per vårdgivare och anger vårdgivarens HSA-id i `careProvider`. Den behöver inte känna till om EI:s post har vårdenhetens, vårdgivarens eller källsystemets HSA-id som logisk adress.

### Användningsfall 2: synk till eHM:s patientindex

```mermaid
sequenceDiagram
  participant S as Synktjänst
  participant A as EI-on-FHIR
  participant H as HSA och tjänstekatalogen
  participant P as eHM:s patientindex
  Note over S,A: Grundladdning
  S->>A: POST $changes utan cursor, sida för sida
  A-->>S: Alla pekare och en cursor
  Note over S,A: Löpande, varje synkintervall
  S->>A: POST $changes (cursor)
  A-->>S: Tillkomna och borttagna pekare och en ny cursor
  S->>S: Aggregera per patient, vårdgivare och källsystem
  S->>H: Slå upp vårdgivarens organisationsnummer
  S->>P: Lägg till eller ta bort uppgifter
```

En kombination av patient, vårdgivare och källsystem läggs till i patientindexet när dess första pekare tillkommer, och tas bort när dess sista pekare tas bort. Pekare utan härledd vårdgivare rapporteras inte. Med längre intervall jämför synktjänsten en fullständig hämtning med patientindexet.

### Användningsfall 3: en FHIR-producent registrerar ett engagemang

```mermaid
sequenceDiagram
  participant F as FHIR-producent
  participant A as EI-on-FHIR
  participant K as Tjänstekatalogen eller federationsmedlemskatalog
  participant R as Register
  F->>A: POST $register (patient, service, actor, endpoint, sourceSystem, lastUpdated)
  A->>A: Validera token, klientroll och källsystem
  A->>K: Kontrollera att endpointen är ansluten med rollen i actor, och slå upp dess vårdgivare
  A->>R: Skapa eller uppdatera pekaren
  A-->>F: Pekaren som den sparats
```

När samma källa också har en EI-post för samma patient, tjänst, aktör och vårdgivare finns två pekare, en med `logicalAddress` och en med `endpoint`. En stödtjänst som kan FHIR väljer den med `endpoint` och hoppar över RIV-TA-anropet. Synken slår ihop dem till en uppgift i patientindexet.

### Trolig utökning: 1177 anpassar sig efter vad som finns för patienten

```mermaid
sequenceDiagram
  participant I as Invånaren
  participant W as 1177
  participant A as EI-on-FHIR
  participant T as Källorna
  I->>W: Loggar in
  W->>A: POST $locate (patient: den inloggade)
  A->>A: Validera token: invånartjänst, bara den inloggades pekare
  A-->>W: Pekare
  W->>W: Välj vilka vårdgivare och informationsmängder vyn ska utgå från
  opt REST-FHIR-tjänster
    W->>T: batch med _summary=count per resurstyp
    T-->>W: Antal per resurstyp, efter källans regler för vad invånaren får se
  end
  W-->>I: Anpassad vy
  I->>W: Väljer
  W->>T: Hämtar informationen
```

I dag frågar 1177 Journalen EI var det finns information, och hämtar sedan från källorna. Med utökningen använder 1177 pekarna också för att forma upplevelsen innan invånaren har valt något: vilka vårdgivare och informationsmängder som visas, i vilken ordning, och vad som kan döljas för att det inte finns något. API:et ändras inte. Uppslaget är detsamma som i användningsfall 1, men konsumenten är en invånartjänst. Det kräver:

- **En klientroll för invånartjänster.** 1177 är en systemklient som agerar för en inloggad invånare. Rollen får bara slå upp pekare för den patient som token anger, eller för den som invånaren är ombud eller vårdnadshavare för enligt 1177:s regler (avsnitt 15).
- **Källan avgör vad som visas.** En pekare säger att källan har något, inte att invånaren får se det. Vårdgivaren bestämmer vad som visas i 1177, till exempel med fördröjd visning. 1177 kan därför använda pekarna för att välja vad den frågar källorna om, men visar inte att något finns förrän källan har svarat. För REST-FHIR-tjänster gör den riktade frågan med `_summary=count` det i ett anrop per källa, och källan prövar sina regler också där (avsnitt 9).
- **Rätt granularitet.** För att anpassa vyn per informationsmängd behöver 1177 antingen pekare per kontrakt, som categorization i EI, eller en riktad fråga till varje källa. Det är samma avvägning som i avsnitt 9.
- **Aktualitet.** Ett nytt besök ska synas när invånaren loggar in. Pekarna är lika aktuella som källornas registreringar i EI och registret.
- **Ändamål.** Visar 1177 något som bara bygger på pekarna, till exempel att det finns uppgifter hos en viss vårdgivare, används indexet till mer än att hitta vart ett anrop ska gå. Det behöver bedömas rättsligt, på samma sätt som synken (avsnitt 3).

## 13. Härledning av vårdgivare

Indexet bestämmer vårdgivaren för varje pekare när den läses in, i den här ordningen:

1. **Från registret:** vårdgivaren för endpointens organisation i tjänstekatalogen.
2. **Från EI, dataController:** om den är en vårdgivare i HSA.
3. **Från EI, logicalAddress:** organisationen för den logiska adressen, och därifrån uppåt i HSA till vårdgivaren.
4. **Från EI, källsystemet:** ett register över källsystem som bara betjänar en vårdgivare.

Går vårdgivaren inte att bestämma saknar pekaren `careProvider`. Den syns ändå i uppslag på patient och tjänst, men inte i ett uppslag avgränsat till vårdgivare, och synken rapporterar den inte. Sådana pekare läggs i en kö för manuell hantering, och andelen följs upp.

HSA ändras när verksamheter omorganiseras. Indexet gör därför om härledningen när en organisation byter plats i HSA, och med jämna mellanrum för alla pekare. En pekare som får en ny vårdgivare syns i ändringsflödet som borttagen med den gamla och tillkommen med den nya, så att patientindexet flyttar uppgiften.

## 14. Driftsättning

EI-on-FHIR driftas tillsammans med det nationella EI, nära dess databas, och exponeras bara internt via samverkansinfrastrukturens API-gateway. Registret för FHIR-producenter och de härledda vårdgivarna lagras i en egen databas i samma miljö. Fullständiga hämtningar ur ändringsflödet körs mot en läsreplika om en sådan finns, så att de inte belastar EI:s skrivningar. Synktjänsten driftas för sig.

## 15. Tvärgående aspekter

| Aspekt | Lösning |
|---|---|
| Autentisering | SMART Backend Services. Klienterna är registrerade system |
| Behörighet | Tre klientroller. En stödtjänst får göra uppslag; en synktjänst får dessutom läsa ändringsflödet; en producent får bara registrera och avregistrera sina egna pekare. Patientåtkomst via 1177 (trolig utökning, avsnitt 12) kräver en fjärde roll, som bara får slå upp pekare för den inloggade invånaren och dem hen företräder |
| Spärr | Prövas inte i API:t, som i dagens EI. Stödtjänsten prövar när den lämnar ut journalinformation |
| Loggning | Varje anrop loggas med klient, tidpunkt, operation, parametrar och antal pekare |
| Identifierare | HSA-id anges med `urn:oid:1.2.752.29.4.19`, personnummer och samordningsnummer med HL7 Swedens URI:er. API:et tar emot RIV-TA:s OID:er |
| Tid | EI:s tidsstämplar tolkas som svensk tid och anges med tidszon |
| Fel | `OperationOutcome` med statuskod. `503` när EI inte svarar |
| Kapacitet | Sidindelning i `$changes` och i stora uppslag. Gräns för anrop per klient, med `429` |

## 16. Arkitekturbeslut

| Id | Beslut | Alternativ | Skäl |
|---|---|---|---|
| D1 | FHIR R5 (5.0.0) | R4, som NRL, EHDS-bryggan, EURIDICE och HL7 Swedens basprofiler | Tjänstekatalogen och övriga delar av samverkansinfrastrukturen är R5. Ett API med operationer och `Parameters` skiljer sig lite mellan versionerna, så valet påverkar klienterna mindre än det skulle med resurser |
| D2 | API:et läser EI:s databas eller en läsreplika, som ett nytt gränssnitt i det nationella EI | Anropa FindContent per uppslag; egen kopia fylld via ProcessNotification | FindContent kan inte ge ett ändringsflöde, så användningsfall 2 blir omöjligt. En egen kopia blir ett nytt register att förvalta, och mottagare av notiser får i dag inte lagra posterna |
| D3 | Pekar-API med operationer och `Parameters` | En `DocumentReference` per pekare, som i NRL | Minimal overhead, enkelt för tjänster utan FHIR-stöd, personnummer bara i anropets kropp, och tydligt att en pekare inte är ett dokument. Behöver konsumenter enligt EURIDICE fråga indexet med IHE MHD kan en vy med `DocumentReference` läggas ovanpå senare |
| D4 | En pekare per EI-post eller registrering, ingen sammanslagning | En pekare per patient, källa och tjänst | Enkel och trogen mappning. Den som behöver sammanslagning, som synken, gör den själv |
| D5 | Borttagna pekare syns som `removed` i ändringsflödet, via en borttagslogg i EI | Bara fullständig avstämning | Synken behöver se borttag snabbt för att kunna ta bort uppgifter i patientindexet |
| D6 | EI:s poster är skrivskyddade via API:et | Registrering i EI via API:et | Inga ändringar för källor som implementerar tjänstekontrakten, och EI behöver inget nytt skrivgränssnitt |
| D7 | Ingen spärrprövning i API:t | Prövning per anrop | Klienterna är tekniska stödtjänster utan användare. Prövningen görs när journalinformation lämnas ut, som i dag |
| D8 | Synk med ett eget ändringsflöde och cursor. Inga notiser till konsumenter i första versionen | Bulk Data `$export` och sökning på `_lastUpdated`; notiser via prenumeration | Bulk Data finns bara för R4, och ett flöde med cursor ger både grundladdning och löpande synk i en operation. Inget av användningsfallen kräver notiser; en topic per tjänst kan läggas till senare |
| D9 | Synktjänsten är en egen komponent | Inbyggd i API:et | API:et blir oberoende av eHM:s API, och synken kan ändras eller bytas utan att API:et påverkas |
| D10 | SMART Backend Services med tre klientroller | Bara klientcertifikat | Samma mönster som EHDS-bryggan, och behörigheter kan uttryckas per klient |
| D11 | FHIR-producenter registrerar i ett eget register, med `$register` eller genom att indexet prenumererar hos dem | Översätta registreringar till Update i EI | En post i EI ska gå att anropa med RIV-TA, och en källa som bara har FHIR kan inte det. Registret kräver ingen ändring i EI |
| D12 | Platsen avgör protokollet: `endpoint` för FHIR, `logicalAddress` för RIV-TA | Ett eget fält för protokollet | Ett fält mindre, och ingen risk att plats och protokoll säger emot varandra |
| D13 | En källa med båda gränssnitten har två pekare, som matchas på patient, tjänst, aktör och vårdgivare, via IG:ns koppling från EI:s kontrakt (avsnitt 7) | Slå ihop till en pekare med två platser | Ingen samordning mellan EI och registret vid skrivning. Med härledd vårdgivare behöver producenten inte ange samma logiska adress som i EI |
| D14 | Indexet härleder vårdgivaren när pekaren läses in, och gör om det när HSA ändras | Varje konsument går uppåt i HSA själv | Görs en gång och lika för alla. EHDS-bryggan kan avgränsa på vårdgivare, och synken får vårdgivaren direkt |
| D15 | Pekaren anger tjänst (`service`) och aktör (`actor`). För FHIR är tjänsten IG:n och aktören en ActorDefinition i IG:n, båda med canonical URL utan version | Bara tjänst; profil eller resurstyp i stället för ActorDefinition | EI:s categorization anger vilket kontrakt källan stöder inom domänen, till exempel GetDiagnosis, och utan den kan en stödtjänst inte avgöra om källan har något för just det kontraktet. ActorDefinition är FHIR:s sätt att uttrycka vad ett system åtar sig i en IG, och tjänsten väljer själv om den har en per profil eller grupperar profiler i roller. Endpointens CapabilityStatement kan ange samma ActorDefinition, så att pekaren och endpointens förmåga går att stämma av mot varandra. Med samma URL som i tjänstekatalogen kontrollerar indexet en registrering mot katalogen utan översättning |
| D18 | Version hålls utanför indexet. `service` och `actor` anges utan version, utom när tjänstens IG har tjänstespecifika skäl att ta med den (avsnitt 6) | Version i pekaren som i tjänstekatalogen (`url|version`) | En region som uppdaterar sin implementation ska inte behöva ge sina pekare en ny identitet. Vilka versioner en endpoint stöder är en egenskap hos endpointen, och den hålls i tjänstekatalogen |
| D16 | För tjänster som bara finns som FHIR-IG anger `actor` en sammansatt roll. Indexet kontrollerar mot tjänstekatalogen eller en federationsmedlemskatalog att endpointen är ansluten med rollen (avsnitt 8) | En categorization eller ActorDefinition per profil, som tjänstekontrakt i en tjänstedomän; ingen kontroll av rollen | En profil är inget gränssnitt, och pekare för profiler med inbördes beroenden kan konsumenten inte lita på var för sig. En roll är det som ansluts och testas, så en pekare betyder både att källan har information och att den är ansluten för att lämna ut den |
| D17 | För tjänster där konsumenten hämtar allt, som NPÖ, har pekaren en roll som täcker hela IG:n. Konsumenten frågar källan vad som finns per resurstyp (avsnitt 9) | En pekare per informationsmängd, som med categorization i EI | I FHIR är frågan om vad som finns ett anrop per källa, inte ett per kontrakt. Pekare per informationsmängd blir fler att hålla aktuella och kan säga emot källan |
| D19 | Kopplingen mellan EI och FHIR görs per kontrakt och bara från EI till FHIR. Varje kontrakt som finns i båda världarna mappas till en ActorDefinition, och flera kontrakt får mappas till samma (avsnitt 7) | Koppling per tjänstedomän och IG; koppling åt båda hållen | En IG kan samla kontrakt från flera domäner, och ett kontrakt kan bli en egen IG, så domänen är ingen hållbar nyckel. EI ska föras över till FHIR, inte tvärtom, så en mappning som bara går framåt räcker och tillåter att flera kontrakt delar en roll. Bara kontrakt som finns i båda världarna behöver mappas |

## 17. Risker och öppna frågor

| Risk eller fråga | Konsekvens | Hantering |
|---|---|---|
| EI:s förvaltning kan inte ge läsåtkomst till databasen eller bygga borttagsloggen | D2 och D5 faller | Stäm av tidigt. Reservlösning: egen kopia via ProcessNotification, efter beslut om lagring |
| Fullständig hämtning ur ändringsflödet är stor | Grundladdning och avstämning belastar EI och tar lång tid | Läsreplika, hämtning nattetid. Utred om en asynkron variant behövs |
| Härledningen av vårdgivare: finns ett attribut i HSA för ansvarig vårdgivare, eller krävs att man går uppåt i trädet? | Påverkar hur vårdgivarhärledningen byggs och hur snabbt den kan göras om | Stäm av med HSA:s förvaltning |
| Omorganisationer i HSA | Pekare med inaktuell vårdgivare, och fel i patientindexet | Gör om härledningen vid ändringar i HSA och periodiskt (avsnitt 13) |
| Pekare där varken dataController eller logisk adress leder till en vårdgivare | Synken kan inte rapportera dem, och de syns inte i uppslag per vårdgivare | Register över källsystem, kö för manuell hantering, mät andelen |
| Mappning mellan EI:s categorization och ActorDefinition för tjänster som finns både som tjänstekontrakt och som FHIR-IG | Pekare från EI och registret för samma kontrakt går inte att jämföra, och en källa med båda gränssnitten syns inte som samma källa | Krav på IG:n enligt avsnitt 7: ActorDefinitions och en ConceptMap per tjänstedomän för de kontrakt IG:n tar över, publicerade innan registret tas i drift för dem |
| Vårdgivarnas uppdrag för synken saknas | Användningsfall 2 kan inte tas i drift | Uppdraget utreds parallellt, och eHM:s sekretesskydd kontrolleras |
| eHM:s API är inte specificerat | Synktjänstens klient kan inte byggas färdigt | Bygg läsning och aggregering först |
| EURIDICE och utkastet till EHDS:s formatakt bygger på FHIR R4 och IHE MHD | Konsumenter enligt EURIDICE kan inte fråga indexet direkt | Vy med `DocumentReference` om behovet uppstår (D3) |
| Fältlistan och nyckeln i EI är inte avstämda mot TKB:n | Mappningen kan behöva ändras | Stäm av mot TKB:n för `riv:itintegration:engagementindex` |
| En källa som byter till FHIR slutar med Update innan den registrerar i registret | Engagemangen syns inte under bytet | Rutin vid byte: registrera i registret först |
| En tjänste-IG per konsumenttjänst: får NPÖ en egen tjänste-IG bredvid 1177-on-FHIR, med roller för samma information | En källa registrerar en pekare per tjänste-IG för samma uppgifter | Utred om pekaren ska gälla en roll som flera tjänste-IG:er delar, eller en informationsmängd |
| Vårdgivarnas FHIR-endpoints finns inte i tjänstekatalogen | Registreringar avvisas | Stäm av hur endpoints för tjänster som Fasta kontakter registreras |
| Patientåtkomst via 1177 är en trolig utökning (avsnitt 12) | En klientroll som agerar för en invånare, och pekare som kan avslöja att det finns uppgifter som invånaren ännu inte får se, till exempel vid fördröjd visning | API:et ändras inte, utökningen läggs i behörigheten. 1177 bekräftar mot källan innan något visas. Ändamålet bedöms rättsligt innan utökningen tas i drift |
| Extensionen för roller (`tk-endpoint-payload-actor`) är ett förslag i tjänstekatalogen ([PR #20](https://github.com/Inera-AB/tjanstekatalog/pull/20)), och en federationsmedlemskatalog behöver samma extension | Registreringar kan inte verifieras mot en roll förrän katalogen har den (D16) | Följ förslaget till beslut. Stäm av anslutningsprocessen per roll, och att federationsmedlemskataloger använder samma extension |

## 18. Referenser

- IG:n i detta repo: `input/` och `sushi-config.yaml`
- [EHDS-bryggans IG](https://github.com/Inera-AB/EHDS-brygga), sidan Arkitektur
- NHS England, [National Record Locator](https://digital.nhs.uk/services/national-record-locator)
- [EU Health Data API](https://build.fhir.org/ig/euridice-org/eu-health-data-api/en/index.html) (EURIDICE), sidorna om medlemsstaternas arkitekturer och capability discovery
- [FHIR R5 ActorDefinition](https://hl7.org/fhir/R5/actordefinition.html)
- [Tjänstekatalogens PR #20](https://github.com/Inera-AB/tjanstekatalog/pull/20): rang, verifieringsstatus och aktör på Endpoint
- [FHIR R5 Subscriptions](https://hl7.org/fhir/R5/subscriptions.html) och [SMART Backend Services](https://hl7.org/fhir/smart-app-launch/backend-services.html)
- Tjänstedomänen `riv:itintegration:engagementindex` och dess TKB
- Promemorian S2026/01360 om eHM:s patientindex
