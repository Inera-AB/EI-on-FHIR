# Användningsfall - EI-on-FHIR: FHIR-API för engagemangsindex v0.1.0

## Användningsfall

IG:n har tre användningsfall. De två första läser pekare. Det tredje gör att engagemang från källor som har valt FHIR i stället för tjänstekontraktet syns på samma sätt som de i EI.

### 1. Stödtjänster hittar var information finns

En av Ineras interna stödtjänster behöver veta var det finns information om en patient innan den anropar en källa. Det sparar anrop till källsystem som inte har något.

EHDS-bryggan är den första konsumenten. Externa konsumenter når bryggans FHIR-yta per vårdgivare bara via eHM:s nationella datainfrastruktur (NDI): patientindexet (PDI), som synktjänsten fyller, pekar ut vårdgivaren, och NTK pekar ut bryggans endpoint för informationsmängden. Bryggan slår sedan upp i EI-on-FHIR var hos vårdgivaren det finns något.

1. Stödtjänsten anropar`POST [base]/$locate`med patienten och vid behov tjänst, aktör och vårdgivare. Se exemplet[Uppslag: anrop](Parameters-LocateRequest.md).
1. API:et kontrollerar att klienten är en behörig stödtjänst, läser pekarna i EI och registret och loggar anropet.
1. Svaret är`Parameters`med en`pointer`per post. Inga pekare betyder att det saknas information för urvalet. Se exemplet[Uppslag: svar](Parameters-LocateResponse.md).
1. Stödtjänsten hämtar informationen där pekaren anger: med RIV-TA via tjänsteplattformen och den logiska adressen, eller med FHIR från endpointen.

EHDS-bryggan arbetar per vårdgivare och anger vårdgivarens HSA-id i `careProvider`. Den behöver inte veta om EI:s post har vårdenhetens, vårdgivarens eller källsystemets HSA-id som logisk adress, eftersom indexet har härlett vårdgivaren. Informationen används som i dag: för att hitta vart ett anrop ska gå. Ett uppslag utan `service` ger alla pekare för patienten, vilket passar en konsument som vill hämta allt om en patient.

### 2. Synk till eHM:s patientindex

En synktjänst förser eHM:s patientindex för vårdgivarnas räkning, utifrån befintlig data i EI och registret. Vårdgivarna behöver då inte rapportera samma vårdrelationer en gång till.

1. **Grundladdning.**Synktjänsten anropar`$changes`utan cursor och fortsätter med den cursor den får tillbaka, tills svaret anger att den är ikapp.
1. **Löpande synk.**Med jämna mellanrum anropar synktjänsten`$changes`med sin senaste cursor och får de pekare som tillkommit eller tagits bort.
1. **Aggregering.**Synktjänsten slår ihop pekarna per patient, vårdgivare och källsystem och lägger till eller tar bort motsvarande uppgifter i patientindexet.
1. **Avstämning.**Med längre intervall gör synktjänsten en ny grundladdning och jämför med patientindexet.

Hur synken använder API:et beskrivs under [Synk till eHM:s patientindex](ehm-sync.md).

### 3. FHIR-producenter registrerar engagemang

En vårdgivare kan välja att implementera en tjänste-IG, till exempel Fasta kontakter i 1177-on-FHIR, i stället för tjänstekontraktet. Dess engagemang behöver då synas för stödtjänsterna och synken, trots att källan inte registrerar i EI.

1. Källan, eller en komponent för dess räkning, anropar`$register`när den får information om en patient inom tjänsten. Den anger tjänstens IG, den roll (ActorDefinition) som endpointen är ansluten med, endpointen och källsystemet. Se exemplet[Registrering: anrop](Parameters-RegisterRequest.md).
1. API:et kontrollerar att klienten är en producent för källsystemet, att endpointen finns i tjänstekatalogen och att den är ansluten med rollen. Vårdgivaren hämtas från endpointens organisation i katalogen. Pekaren sparas i registret.
1. Källan anropar`$register`igen när informationen ändras, och`$unregister`när den inte längre har information om patienten inom tjänsten.
1. Pekaren kommer med i uppslag och i ändringsflödet, tillsammans med pekarna från EI.

I stället för att producenten anropar `$register` kan indexet fylla registret själv, genom att prenumerera på tjänstens topic hos en producent som stöder prenumeration. Det ger samma pekare. Användningsfallet motsvarar Update, för källor som har valt FHIR.

### Trolig utökning: patientåtkomst i 1177

Det är troligt att 1177 kommer att vilja använda indexet för att dynamiskt anpassa invånarens upplevelse efter vilka uppgifter som finns om hen, till exempel genom att bara visa de vårdgivare och informationsmängder där det finns något. Utökningen ingår inte i den här versionen av IG:n, men API:et ska inte behöva ändras för den.

1. Invånaren loggar in i 1177.
1. 1177 anropar`$locate`med den inloggade invånaren som patient.
1. API:et kontrollerar att klienten är en invånartjänst och att patienten är den inloggade, eller någon hen företräder.
1. 1177 använder pekarna för att välja vilka källor och informationsmängder vyn ska utgå från. För REST-FHIR-tjänster frågar 1177 källan vad som finns, med en`batch`och`_summary=count`per resurstyp, innan något visas.

En pekare säger att källan har något, inte att invånaren får se det. Vårdgivaren bestämmer vad som visas i 1177, till exempel med fördröjd visning, så 1177 visar inte att något finns förrän källan har svarat. Utökningen kräver en fjärde klientroll (se [Säkerhet](security.md)) och en rättslig bedömning av ändamålet (se [Öppna frågor](open-issues.md)).

### Aktörer

| | |
| :--- | :--- |
| EI-on-FHIR | Exponerar pekare från EI och registret, härleder vårdgivaren och tar emot registreringar. Kontrollerar klientens behörighet och loggar varje anrop |
| Engagemangsindex | Källan för pekare från källor som implementerar tjänstekontrakten. Tar emot registreringar som i dag |
| FHIR-producent | Källa som implementerar en tjänsts FHIR-IG. Registrerar och avregistrerar sina pekare |
| Stödtjänst | Slår upp pekare för en patient, inom sitt ändamål. Ansvarar för spärr och loggning när den hämtar och lämnar ut journalinformation |
| Synktjänst | Läser ändringsflödet och förser eHM:s patientindex för vårdgivarnas räkning |
| Tjänstekatalogen | Har vårdgivarnas FHIR-endpoints, deras organisation och de roller de är anslutna med |

