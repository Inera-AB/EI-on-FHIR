window.artifactsTableData = {
  "sv": {
    "labels": {
      "type":        "Typ",
      "category":    "Kategori",
      "useGrouping": "Använd gruppering",
      "clearAll":      "Rensa alla",
      "linkToSection": "Länk till detta avsnitt",
      "headings":      "Rubriker",
      "headingsFull":  "Fullständiga",
      "headingsTitle": "Titel",
      "headingsNone":  "Inga"
    },
    "groupDescriptions": {
      "-dyn-capabilitystatement": "<p>Följande artefakter definierar de specifika förmågor som olika typer av system förväntas ha för att följa denna implementationsguide. System som följer denna implementationsguide förväntas deklarera överensstämmelse med en eller flera av följande förmågedeklarationer.</p>\n"
      ,"-dyn-operationdefinition": "<p>Detta är anpassade operationer som kan stödjas av och/eller anropas av system som följer denna implementationsguide.</p>\n"
      ,"-term-valueset": "<p>Dessa definierar uppsättningar av koder som används av system som följer denna implementationsguide.</p>\n"
      ,"-term-codesystem": "<p>Dessa definierar nya kodsystem som används av system som följer denna implementationsguide.</p>\n"
      ,"-ex-example": "<p>Detta är exempelinstanser som visar hur data som produceras och konsumeras av system som följer denna implementationsguide kan se ut.</p>\n"
    },
    "rows": [
      { "p":1, "gid":"-dyn-capabilitystatement", "g":"Beteende: Förmågedeklarationer", "n":"EI-on-FHIR server", "i":"IneraEngagementIndexServer", "t":"CapabilityStatement", "u":"CapabilityStatement-IneraEngagementIndexServer.html", "r":"CapabilityStatement/IneraEngagementIndexServer", "d":"<p>Krav på EI-on-FHIR som server: pekar-API:t med uppslag, ändringsflöde, registrering och avregistrering. Alla operationer anropas med POST och tar emot och returnerar Parameters. API:et har inga resurser.</p>" },
      { "p":2, "gid":"-dyn-operationdefinition", "g":"Beteende: Operationsdefinitioner", "n":"Avregistrering: $unregister", "i":"unregister", "t":"OperationDefinition", "u":"OperationDefinition-unregister.html", "r":"OperationDefinition/unregister", "d":"<p>En FHIR-producent tar bort en av sina pekare ur registret, när källan inte längre har information om patienten inom tjänsten. Pekaren syns som borttagen i ändringsflödet.</p>" },
      { "p":2, "gid":"-dyn-operationdefinition", "g":"Beteende: Operationsdefinitioner", "n":"Registrering: $register", "i":"register", "t":"OperationDefinition", "u":"OperationDefinition-register.html", "r":"OperationDefinition/register", "d":"<p>En FHIR-producent registrerar att dess källsystem har information om en patient inom en tjänst, och var den hämtas. Pekaren sparas i EI-on-FHIR:s register. En pekare identifieras av patient, service, actor och endpoint: finns den redan uppdateras den, annars skapas den.</p>" },
      { "p":2, "gid":"-dyn-operationdefinition", "g":"Beteende: Operationsdefinitioner", "n":"Uppslag: $locate", "i":"locate", "t":"OperationDefinition", "u":"OperationDefinition-locate.html", "r":"OperationDefinition/locate", "d":"<p>Slår upp var det finns information om en patient. Svaret innehåller de pekare från EI och från registret som matchar, avgränsat till tjänst, aktör och vårdgivare när de anges. Anropas med POST, så att patientens identitet bara förs i anropets kropp.</p>" },
      { "p":2, "gid":"-dyn-operationdefinition", "g":"Beteende: Operationsdefinitioner", "n":"Ändringsflöde: $changes", "i":"changes", "t":"OperationDefinition", "u":"OperationDefinition-changes.html", "r":"OperationDefinition/changes", "d":"<p>Ett ändringsflöde över alla pekare från EI och registret, för synk till eHM:s patientindex. Utan cursor ger flödet alla aktuella pekare som tillkomna. Med cursor ger det de pekare som har tillkommit eller tagits bort sedan cursorn. Svaret är en sida i flödet med en ny cursor.</p>" },
      { "p":3, "gid":"-term-valueset", "g":"Terminologi: Värdemängder", "n":"Ändringar av pekare", "i":"IneraPointerChangeValueSet", "t":"ValueSet", "u":"ValueSet-IneraPointerChangeValueSet.html", "r":"ValueSet/IneraPointerChangeValueSet", "d":"<p>Alla koder i kodsystemet för ändringar av pekare.</p>" },
      { "p":4, "gid":"-term-codesystem", "g":"Terminologi: Kodsystem", "n":"Kodsystem för ändringar av pekare", "i":"IneraPointerChangeCodeSystem", "t":"CodeSystem", "u":"CodeSystem-IneraPointerChangeCodeSystem.html", "r":"CodeSystem/IneraPointerChangeCodeSystem", "d":"<p>Hur en pekare har ändrats, i ändringsflödet från $changes.</p>" },
      { "p":5, "gid":"-ex-example", "g":"Exempel: Exempelinstanser", "n":"Avregistrering: anrop", "i":"UnregisterRequest", "t":"Parameters", "u":"Parameters-UnregisterRequest.html", "r":"Parameters/UnregisterRequest", "d":"<p>Källsystemet har inte längre information om patientens fasta kontakter. POST [base]/$unregister med detta i kroppen.</p>" },
      { "p":5, "gid":"-ex-example", "g":"Exempel: Exempelinstanser", "n":"Avregistrering: svar", "i":"UnregisterResponse", "t":"Parameters", "u":"Parameters-UnregisterResponse.html", "r":"Parameters/UnregisterResponse", "d":"<p>Pekaren togs bort, och syns som borttagen i ändringsflödet.</p>" },
      { "p":5, "gid":"-ex-example", "g":"Exempel: Exempelinstanser", "n":"Registrering: anrop", "i":"RegisterRequest", "t":"Parameters", "u":"Parameters-RegisterRequest.html", "r":"Parameters/RegisterRequest", "d":"<p>Källsystemet SE0000000000-SYS1 registrerar att det har information om patientens fasta kontakter. Endpointen är ansluten med rollen i actor i tjänstekatalogen. POST [base]/$register med detta i kroppen. Tjänsten är Fasta kontakter i 1177-on-FHIR. IG:n har ännu ingen ActorDefinition, så rollens URL är antagen.</p>" },
      { "p":5, "gid":"-ex-example", "g":"Exempel: Exempelinstanser", "n":"Registrering: svar", "i":"RegisterResponse", "t":"Parameters", "u":"Parameters-RegisterResponse.html", "r":"Parameters/RegisterResponse", "d":"<p>Pekaren som den har sparats. Indexet har hämtat vårdgivaren från endpointens organisation i tjänstekatalogen.</p>" },
      { "p":5, "gid":"-ex-example", "g":"Exempel: Exempelinstanser", "n":"Uppslag: anrop", "i":"LocateRequest", "t":"Parameters", "u":"Parameters-LocateRequest.html", "r":"Parameters/LocateRequest", "d":"<p>EHDS-bryggan slår upp var det finns information om patienten hos vårdgivaren SE0000000000-VG01, för alla tjänster. POST [base]/$locate med detta i kroppen.</p>" },
      { "p":5, "gid":"-ex-example", "g":"Exempel: Exempelinstanser", "n":"Uppslag: svar", "i":"LocateResponse", "t":"Parameters", "u":"Parameters-LocateResponse.html", "r":"Parameters/LocateResponse", "d":"<p>Två pekare för patienten hos vårdgivaren. Den första kommer från EI och hämtas med RIV-TA via vårdenhetens logiska adress; indexet har härlett vårdgivaren ur den. Den andra kommer från registret och hämtas med FHIR från endpointen. Tjänsten är Fasta kontakter i 1177-on-FHIR. IG:n har ännu ingen ActorDefinition, så rollens URL är antagen.</p>" },
      { "p":5, "gid":"-ex-example", "g":"Exempel: Exempelinstanser", "n":"Ändringsflöde: anrop", "i":"ChangesRequest", "t":"Parameters", "u":"Parameters-ChangesRequest.html", "r":"Parameters/ChangesRequest", "d":"<p>Synktjänsten hämtar ändringar sedan förra anropet. POST [base]/$changes med detta i kroppen.</p>" },
      { "p":5, "gid":"-ex-example", "g":"Exempel: Exempelinstanser", "n":"Ändringsflöde: svar", "i":"ChangesResponse", "t":"Parameters", "u":"Parameters-ChangesResponse.html", "r":"Parameters/ChangesResponse", "d":"<p>Tre ändringar. Vårdenheten SE0000000000-VE02 har flyttats till vårdgivaren SE0000000000-VG02 i HSA, så EI-pekaren kommer som borttagen med den gamla vårdgivaren och tillkommen med den nya. Dessutom har en FHIR-producent registrerat en pekare. Synktjänsten är ikapp, eftersom more är false.</p>" }
    ]
  }
};
