# Tjänster och aktörer - EI-on-FHIR: FHIR-API för engagemangsindex v0.1.0

## Tjänster och aktörer

En pekare anger tjänst (`service`) och aktör (`actor`). Sidan beskriver vad de betyder för tjänster som finns som tjänstekontrakt, som FHIR-IG eller som båda, och vad en tjänsts IG behöver publicera för att dess pekare ska fungera i indexet.

### Tjänst och aktör

| | | |
| :--- | :--- | :--- |
| Tjänst,`service` | Tjänstedomänen (serviceDomain) | Tjänstens IG: ImplementationGuide-resursens canonical URL, som i tjänstekatalogen men utan version |
| Aktör,`actor` | categorization: vilket kontrakt källan stöder inom domänen, till exempel GetDiagnosis | En ActorDefinition i tjänstens IG: vad källan åtar sig |

ActorDefinition är FHIR R5:s sätt att beskriva vad ett system åtar sig i en IG. Med `capabilities` pekar den ut ett CapabilityStatement som anger profiler, interaktioner, sökparametrar och operationer. Endpointens eget CapabilityStatement kan ange rollens CapabilityStatement i `instantiates`.

### Renodlade FHIR-tjänster: roller i stället för profiler

I RIV-TA är tjänstekontraktet det en källa ansluts med, ett kontrakt i taget, och EI:s categorization följer den indelningen. Flyttar man den rakt över till FHIR blir det en aktör per profil. Det passar dåligt:

* **En profil är inget gränssnitt.** Den beskriver hur en resurs ser ut, inte vilka anrop källan svarar på.
* **Profilerna hänger ihop.** En resurs refererar ofta till andra. En konsument som får en pekare för en profil vet inte om källan också svarar på de resurser som profilen refererar till.
* **Fler pekare utan mer information.** Med en pekare per profil får konsumenten själv sätta ihop flera pekare för samma patient och källa.

En tjänst som bara finns som FHIR-IG beskriver därför sammansatta roller, med en ActorDefinition per roll. En roll är det en konsument behöver kunna lita på tillsammans: vilka profiler källan lämnar, vilka interaktioner och sökningar den stöder och vilka refererade resurser den svarar på. En roll per profil går fortfarande att välja när profilerna verkligen är oberoende av varandra. Tjänsten behöver ingen categorization.

### Verifierad anslutning

Med roller är det som står i pekaren samma sak som det endpointen ansluts med. Därför kan indexet verifiera att endpointen är ansluten med rollen innan det tar emot en registrering:

* **I tjänstekatalogen,** som är centralt kurerad, ansluts endpointen med en eller flera roller efter en anslutningsprocess, till exempel test mot rollens CapabilityStatement.
* **I en federationsmedlemskatalog** publicerar varje medlem sina endpoints och roller, och federationen ansvarar för vilka som är medlemmar och vad de får intyga.

Endpoint i R5 har inget element för en ActorDefinition. Tjänstekatalogen anger därför rollerna med extensionen [`tk-endpoint-payload-actor`](https://github.com/Inera-AB/tjanstekatalog/pull/20) på `Endpoint.payload`, bredvid den extension som anger IG:n, med en förekomst per roll. Värdet är rollens canonical URL med version (`url|version`). Indexet söker med katalogens sökparameter `actor` på Endpoint, där en URL utan version matchar alla versioner. En federationsmedlemskatalog använder samma extension.

`$register` tar bara emot en pekare om endpointen har rollen i `actor` i katalogen, och det gäller också pekare som indexet hämtar genom prenumeration. Tas rollen bort från endpointen tar indexet bort endpointens pekare för rollen, och de syns som `removed` i ändringsflödet. En pekare betyder då både att källan har information om patienten och att den är ansluten för att lämna ut den.

### Tjänster som hämtar allt

Vissa konsumenter, som NPÖ och 1177 Journalen, vill hämta allt om en patient från varje källa som har något. För en sådan FHIR-tjänst behöver indexet inte veta vilka informationsmängder det finns information för hos patienten. Konsumenten behöver veta var det finns något om patienten, vilket pekaren säger, och att källan stöder tjänstens IG, vilket rollen säger. Pekaren har då en roll som täcker hela IG:n, och det blir en pekare per patient, källa och tjänst.

Vad som finns för patienten frågar konsumenten källan om:

| | |
| :--- | :--- |
| Tjänstekatalogen: IG och roll på endpointen, och rollens CapabilityStatement | Vad källan kan lämna |
| Capability discovery: endpointens CapabilityStatement (`/metadata`) | Vad just den källan stöder |
| En riktad fråga: en`batch`med en sökning per resurstyp och`_summary=count` | Vad som finns för patienten, per resurstyp |

```
{ "resourceType": "Bundle", "type": "batch", "entry": [
  { "request": { "method": "GET", "url": "Condition?patient:identifier=http://electronichealth.se/identifier/personnummer|191212121212&_summary=count" } },
  { "request": { "method": "GET", "url": "MedicationStatement?patient:identifier=http://electronichealth.se/identifier/personnummer|191212121212&_summary=count" } } ] }

```

Den riktade frågan är ett anrop per källa. Svaret har en `searchset` med `total` per sökning, och sökningarna ligger i anropets kropp, så patientens identitet hamnar inte i en URL. Källan prövar sin åtkomstkontroll också på den, så antalet avser det konsumenten får se.

Indexet svarar alltså på var, och källan på vad. Pekaren ändras bara när källan får sin första eller förlorar sin sista information om patienten inom tjänsten, och indexet kan inte säga emot källan om vilka informationsmängder som har innehåll. Det är samma uppdelning som i eHM:s NDI: PDI anger vårdgivare och journalsystem per patient, och NTK vilka informationsmängder en endpoint stöder.

En roll för en sådan tjänst ska kräva sökning per patient på alla resurstyper i IG:n, och `batch` med `_summary=count`. Flera roller behövs när källor stöder olika delar av IG:n, eller när konsumenter bara vill ha en informationsmängd som de flesta källor saknar.

### Tjänster med både tjänstekontrakt och FHIR-IG

För vissa tjänster, till exempel Fasta kontakter, kan en källa välja mellan tjänstekontraktet och FHIR-IG:n. Då finns pekare för samma tjänst i två former, och indexet behöver en koppling mellan dem.

* **Per kontrakt, inte per domän.** En FHIR-IG behöver inte motsvara en tjänstedomän. Den kan samla kontrakt från flera domäner, och ett enskilt kontrakt kan bli en egen IG. Kopplingen mappar därför varje kontrakt, identifierat med tjänstedomän och categorization, till en ActorDefinition. Flera kontrakt får mappas till samma ActorDefinition, men ett kontrakt mappas till högst en.
* **Bara från EI till FHIR.** EI ska tas med in i FHIR, men ingen konsument behöver gå tillbaka. Bara kontrakt som finns i båda världarna mappas.
* **Ett uppslag i FHIR-form ger också EI:s pekare.** Ett uppslag avgränsat till en IG eller ActorDefinition ger också EI:s pekare för de kontrakt som mappas dit, och pekarna behåller sin egen form i svaret. Ett uppslag med tjänstedomän och categorization översätts inte, och ger bara EI:s pekare.
* **Samma källa känns igen.** En källa med båda gränssnitten har två pekare. Indexet mappar EI:s pekare till IG och ActorDefinition och jämför den med registrets.

Ägaren av FHIR-IG:n publicerar kopplingen i IG:n, för de kontrakt som IG:n tar över, och indexet läser in den därifrån. Ett kontrakt som finns i båda världarna tar inte registret i drift förrän kopplingen är publicerad.

### Vad tjänstens IG publicerar

| | | |
| :--- | :--- | :--- |
| ActorDefinition per roll, med`capabilities` | Ja | Ja |
| ConceptMap från categorization till ActorDefinition, en per tjänstedomän som IG:n tar över kontrakt från | Nej | Ja |

I varje ConceptMap är källan en tjänstedomäns categorization-koder och målet ActorDefinitionernas canonical URL:er utan version. Relationen är `equivalent` när en kod och en ActorDefinition motsvarar varandra exakt, och `source-is-narrower-than-target` när en roll täcker flera koder.

### Exempel: Fasta kontakter

Exemplet är illustrativt. Fasta kontakters IG är inte publicerad, och koder och URL:er inom hakparentes är platshållare. Antag att tjänsten omfattar patientens fasta läkarkontakt och fasta vårdkontakt, och att IG:n beskriver en roll för källor som lämnar båda:

```
{
  "resourceType": "ActorDefinition",
  "url": "https://fhir.inera.se/ig/[fasta-kontakter]/ActorDefinition/[kalla-fasta-kontakter]",
  "name": "KallaFastaKontakter",
  "title": "Källa för fasta kontakter",
  "status": "draft",
  "type": "system",
  "documentation": "Lämnar patientens fasta läkarkontakt och fasta vårdkontakt, svarar på sökning per patient och på läsning av de roller, personer och organisationer som kontakterna refererar till.",
  "capabilities": "https://fhir.inera.se/ig/[fasta-kontakter]/CapabilityStatement/[kalla-fasta-kontakter]"
}

```

Finns tjänsten också som tjänstedomän med två kontrakt, publicerar IG:n en ConceptMap där båda koderna är snävare än rollen:

```
{
  "resourceType": "ConceptMap",
  "url": "https://fhir.inera.se/ig/[fasta-kontakter]/ConceptMap/[categorization-till-roll]",
  "status": "draft",
  "sourceScopeUri": "[riv:…:fasta-kontakter]",
  "targetScopeUri": "https://fhir.inera.se/ig/[fasta-kontakter]/ImplementationGuide/[inera.fastakontakter]",
  "group": [{
    "source": "[kodsystem för categorization i tjänstedomänen]",
    "target": "https://fhir.inera.se/ig/[fasta-kontakter]/ImplementationGuide/[inera.fastakontakter]",
    "element": [
      { "code": "[flk]", "target": [{ "code": "https://fhir.inera.se/ig/[fasta-kontakter]/ActorDefinition/[kalla-fasta-kontakter]", "relationship": "source-is-narrower-than-target" }] },
      { "code": "[fvk]", "target": [{ "code": "https://fhir.inera.se/ig/[fasta-kontakter]/ActorDefinition/[kalla-fasta-kontakter]", "relationship": "source-is-narrower-than-target" }] }
    ]
  }]
}

```

Tjänstekatalogen har endpointen `https://fhir.vg01.example.org/fhir` för vårdgivaren SE0000000000-VG01, med IG:n i `tk-endpoint-payload-profile` och rollen i `tk-endpoint-payload-actor`, båda med version. En registrering med rollens URL utan version och den endpointen tas emot, och den behöver inte göras om när endpointen går över till en nyare version; se [Registrering: anrop](Parameters-RegisterRequest.md). En registrering med en roll som endpointen inte är ansluten med avvisas, och det gör också en registrering från en endpoint som inte finns i katalogen.

Har samma källsystem också en post i EI för den fasta läkarkontakten, ger ett uppslag på IG:ns URL och rollen både registrets pekare och EI:s pekare med `[flk]`. En stödtjänst som kan FHIR väljer den med `endpoint`. Ett uppslag med tjänstedomänen och `[flk]` ger bara EI:s pekare, eftersom kopplingen bara går från EI till FHIR.

En IG som samlar kontrakt från flera domäner, till exempel en IG för NPÖ med en roll för hela IG:n, publicerar en ConceptMap per domän där varje kontrakt mappas till samma roll. Ett uppslag med IG:ns URL ger då EI:s pekare för alla dessa kontrakt.

