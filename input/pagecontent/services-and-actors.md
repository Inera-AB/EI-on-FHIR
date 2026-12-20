En pekare anger tjänst (`service`) och aktör (`actor`). Sidan beskriver vad de betyder för tjänster som finns som tjänstekontrakt, som FHIR-IG eller som båda, och vad en tjänste-IG behöver publicera för att dess pekare ska fungera i indexet.

### Tjänst och aktör

| | Tjänstekontrakt (pekare från EI) | FHIR-IG (pekare från registret) |
|---|---|---|
| Tjänst, `service` | Tjänstedomänen (serviceDomain) | Tjänste-IG:n: ImplementationGuide-resursens canonical URL, som i tjänstekatalogen men utan version, till exempel `https://fhir.inera.se/ig/1177-on-fhir/ImplementationGuide/inera.fhir.1177-on-fhir` |
| Aktör, `actor` | categorization: vilket kontrakt källan stöder inom domänen, till exempel GetObservations | En ActorDefinition i tjänste-IG:n: vad källan åtar sig |
{:.grid}

ActorDefinition är FHIR R5:s sätt att beskriva vad ett system åtar sig i en IG. Med `capabilities` pekar den ut ett CapabilityStatement som anger profiler, interaktioner, sökparametrar och operationer. Endpointens eget CapabilityStatement kan ange rollens CapabilityStatement i `instantiates`.

### Tjänste-IG och domän-IG

Ineras IG:er är uppdelade i skikt:

| Skikt | Exempel | Innehåll | Roll i indexet |
|---|---|---|---|
| Tjänst | [1177-on-FHIR](https://github.com/Inera-AB/1177-on-fhir) | Vilka profiler tjänsten stöder, mappning mot tjänstekontrakt och tjänstens tillämpning av regelverk | `service`, och roller som är `actor` |
| Klinisk domän | [JoL-on-FHIR](https://github.com/Inera-AB/jol-on-fhir) | Kliniska profiler och mappning mot informationsmodellen | Ingen |
| Grunddata | [Inera Core](https://github.com/Inera-AB/inera-core) | Patient, Practitioner, PractitionerRole, Organization och HealthcareService | Ingen |
{:.grid}

Det är tjänste-IG:n som beskriver vad en källa åtar sig, så det är den som anges i `service` och som har rollerna. En domän-IG beskriver information, inte gränssnitt, och förekommer inte i pekare. En profil från JoL-on-FHIR syns i indexet bara genom att en roll i en tjänste-IG pekar ut den i sitt CapabilityStatement.

### Renodlade FHIR-tjänster: roller i stället för profiler

I RIV-TA är tjänstekontraktet det en källa ansluts med, ett kontrakt i taget, och EI:s categorization följer den indelningen. Flyttar man den rakt över till FHIR blir det en aktör per profil. Det passar dåligt:

- **En profil är inget gränssnitt.** Den beskriver hur en resurs ser ut, inte vilka anrop källan svarar på.
- **Profilerna hänger ihop.** En resurs refererar ofta till andra. En konsument som får en pekare för en profil vet inte om källan också svarar på de resurser som profilen refererar till.
- **Fler pekare utan mer information.** Med en pekare per profil får konsumenten själv sätta ihop flera pekare för samma patient och källa.

En tjänst som bara finns som FHIR-IG beskriver därför sammansatta roller, med en ActorDefinition per roll. En roll är det en konsument behöver kunna lita på tillsammans: vilka profiler källan lämnar, vilka interaktioner och sökningar den stöder och vilka refererade resurser den svarar på. En roll per profil går fortfarande att välja när profilerna verkligen är oberoende av varandra. Tjänsten behöver ingen categorization.

1177-on-FHIR:s CapabilityStatement för [producenter av fasta kontakter](https://github.com/Inera-AB/1177-on-fhir/blob/main/input/fsh/CapabilityStatement.fsh) beskriver en sådan roll. Den omfattar sökning på CareTeam enligt två profiler från JoL-on-FHIR, Fast kontakt och Team, och läsning av de PractitionerRole, Practitioner, Organization och Patient som de refererar till, med följesedlar (Provenance). Med en pekare per profil skulle samma källa få två pekare per patient, och en pekare för Team säger lite utan den fasta kontakt som nås via teamet. 1177-on-FHIR har ännu ingen ActorDefinition. API:ts exempel antar en med samma id som CapabilityStatement, `producent-fasta-kontakter`.

### Verifierad anslutning

Med roller är det som står i pekaren samma sak som det endpointen ansluts med. Därför kan indexet verifiera att endpointen är ansluten med rollen innan det tar emot en registrering:

- **I tjänstekatalogen,** som är centralt kurerad, ansluts endpointen med en eller flera roller efter en anslutningsprocess, till exempel test mot rollens CapabilityStatement.
- **I en federationsmedlemskatalog** publicerar varje medlem sina endpoints och roller, och federationen ansvarar för vilka som är medlemmar och vad de får intyga.

Endpoint i R5 har inget element för en ActorDefinition. Tjänstekatalogen anger därför rollerna med extensionen [`tk-endpoint-payload-actor`](https://github.com/Inera-AB/tjanstekatalog/pull/20) på `Endpoint.payload`, bredvid den extension som anger IG:n, med en förekomst per roll. Värdet är rollens canonical URL med version (`url|version`). Indexet söker med katalogens sökparameter `actor` på Endpoint, där en URL utan version matchar alla versioner. En federationsmedlemskatalog använder samma extension.

`$register` tar bara emot en pekare om endpointen har rollen i `actor` i katalogen, och det gäller också pekare som indexet hämtar genom prenumeration. Tas rollen bort från endpointen tar indexet bort endpointens pekare för rollen, och de syns som `removed` i ändringsflödet. En pekare betyder då både att källan har information om patienten och att den är ansluten för att lämna ut den.

### Tjänster som hämtar allt

Vissa konsumenter, som NPÖ och 1177 Journalen, vill hämta allt om en patient från varje källa som har något. För en sådan FHIR-tjänst behöver indexet inte veta vilka informationsmängder det finns information för hos patienten. Konsumenten behöver veta var det finns något om patienten, vilket pekaren säger, och att källan stöder tjänste-IG:n, vilket rollen säger. Pekaren har då en roll som täcker hela IG:n, och det blir en pekare per patient, källa och tjänst.

Vad som finns för patienten frågar konsumenten källan om:

| Sätt | Svarar på |
|---|---|
| Tjänstekatalogen: IG och roll på endpointen, och rollens CapabilityStatement | Vad källan kan lämna |
| Capability discovery: endpointens CapabilityStatement (`/metadata`) | Vad just den källan stöder |
| En riktad fråga: en `batch` med en sökning per resurstyp och `_summary=count` | Vad som finns för patienten, per resurstyp |
{:.grid}

```json
{ "resourceType": "Bundle", "type": "batch", "entry": [
  { "request": { "method": "GET", "url": "Condition?patient:identifier=http://electronichealth.se/identifier/personnummer|191212121212&_summary=count" } },
  { "request": { "method": "GET", "url": "MedicationStatement?patient:identifier=http://electronichealth.se/identifier/personnummer|191212121212&_summary=count" } } ] }
```

Den riktade frågan är ett anrop per källa. Svaret har en `searchset` med `total` per sökning, och sökningarna ligger i anropets kropp, så patientens identitet hamnar inte i en URL. Källan prövar sin åtkomstkontroll också på den, så antalet avser det konsumenten får se.

Indexet svarar alltså på var, och källan på vad. Pekaren ändras bara när källan får sin första eller förlorar sin sista information om patienten inom tjänsten, och indexet kan inte säga emot källan om vilka informationsmängder som har innehåll. Det är samma uppdelning som i eHM:s NDI: PDI anger vårdgivare och journalsystem per patient, och NTK vilka informationsmängder en endpoint stöder.

En roll för en sådan tjänst ska kräva sökning per patient på alla resurstyper i IG:n, och `batch` med `_summary=count`. Har IG:n flera profiler på samma resurstyp räknar en sökning per resurstyp alla tillsammans, så rollen behöver också ange en sökparameter som skiljer profilerna åt, se exemplet nedan. Flera roller behövs när källor stöder olika delar av IG:n, eller när konsumenter bara vill ha en informationsmängd som de flesta källor saknar.

### Tjänster med både tjänstekontrakt och FHIR-IG

För vissa informationsmängder kan en källa välja mellan tjänstekontraktet och en tjänste-IG. Då finns pekare för samma information i två former, och indexet behöver en koppling mellan dem.

- **Per kontrakt, inte per domän.** En tjänste-IG behöver inte motsvara en tjänstedomän. Den kan samla kontrakt från flera domäner, och ett enskilt kontrakt kan bli en egen IG. Kopplingen mappar därför varje kontrakt, identifierat med tjänstedomän och categorization, till en ActorDefinition. Flera kontrakt får mappas till samma ActorDefinition, men ett kontrakt mappas till högst en.
- **Bara från EI till FHIR.** EI ska tas med in i FHIR, men ingen konsument behöver gå tillbaka. Bara kontrakt som finns i båda världarna mappas.
- **Ett uppslag i FHIR-form ger också EI:s pekare.** Ett uppslag avgränsat till en IG eller ActorDefinition ger också EI:s pekare för de kontrakt som mappas dit, och pekarna behåller sin egen form i svaret. Ett uppslag med tjänstedomän och categorization översätts inte, och ger bara EI:s pekare.
- **Samma källa känns igen.** En källa med båda gränssnitten har två pekare. Indexet mappar EI:s pekare till IG och ActorDefinition och jämför den med registrets.

Ägaren av tjänste-IG:n publicerar kopplingen i IG:n, för de kontrakt som IG:n tar över, och indexet läser in den därifrån. Ett kontrakt som finns i båda världarna tar inte registret i drift förrän kopplingen är publicerad.

### Vad tjänste-IG:n publicerar

| | Bara FHIR-IG | Både tjänstekontrakt och FHIR-IG |
|---|---|---|
| ActorDefinition per roll, med `capabilities` | Ja | Ja |
| ConceptMap från categorization till ActorDefinition, en per tjänstedomän som IG:n tar över kontrakt från | Nej | Ja |
{:.grid}

I varje ConceptMap är källan en tjänstedomäns categorization-koder och målet ActorDefinitionernas canonical URL:er utan version. Relationen är `equivalent` när en kod och en ActorDefinition motsvarar varandra exakt, och `source-is-narrower-than-target` när en roll täcker flera koder.

### Exempel: två kontrakt som blir Observation

Exemplet är illustrativt. JoL-on-FHIR har ännu inga profiler för Observation, och 1177-on-FHIR inga roller för dem. Profiler, roller och categorization-koder inom hakparentes är platshållare.

Mätvärden och mödravård hämtas i dag med två tjänstekontrakt i två tjänstedomäner. I FHIR blir båda Observation, men med olika profiler för samma resurs:

| Tjänstekontrakt | Tjänstedomän | categorization | Profil i JoL-on-FHIR | Roll i 1177-on-FHIR |
|---|---|---|---|---|
| GetObservations | `riv:clinicalprocess:healthcond:basic` | `[go]` | Observation enligt `[inera-observation]` | `[producent-observationer]` |
| GetMaternityMedicalHistory | `riv:clinicalprocess:healthcond:actoutcome` | `[mmh]` | Observation enligt `[inera-maternity-observation]` | `[producent-modravard]` |
{:.grid}

Exemplet visar tre saker:

- **Resurstypen räcker inte.** Ett kontrakt motsvaras av en profil och en roll, inte av en resurstyp. Att en källa har Observation för patienten säger inte om det är mätvärden eller mödravård, och de flesta källor som har mätvärden har ingen mödravård. Därför mappas varje kontrakt till sin roll, och pekarna hålls isär.
- **En ConceptMap per domän.** Kontrakten kommer från två domäner, så 1177-on-FHIR publicerar två ConceptMaps med en kod var. Båda koderna mappas `equivalent`, eftersom kontrakt och roll motsvarar varandra exakt.
- **Rollen anger hur profilerna skiljs åt.** Rollens CapabilityStatement anger profilen i `supportedProfile` och en sökparameter som skiljer den från andra profiler på Observation, till exempel `category`. En riktad fråga med `_summary=count` på Observation utan den räknar både mätvärden och mödravård.

Rollen för mödravård:

```json
{
  "resourceType": "ActorDefinition",
  "url": "https://fhir.inera.se/ig/1177-on-fhir/ActorDefinition/[producent-modravard]",
  "name": "[ProducentModravard]",
  "title": "Producent av mödravårdsuppgifter för 1177",
  "status": "draft",
  "type": "system",
  "documentation": "Lämnar uppgifter ur mödravårdsjournalen som Observation enligt [inera-maternity-observation]. Svarar på sökning per patient och category, och på läsning av de resurser som observationerna refererar till.",
  "capabilities": "https://fhir.inera.se/ig/1177-on-fhir/CapabilityStatement/[producent-modravard]"
}
```

ConceptMapen för `riv:clinicalprocess:healthcond:actoutcome`:

```json
{
  "resourceType": "ConceptMap",
  "url": "https://fhir.inera.se/ig/1177-on-fhir/ConceptMap/[actoutcome-till-roll]",
  "status": "draft",
  "sourceScopeUri": "[riv:clinicalprocess:healthcond:actoutcome]",
  "targetScopeUri": "https://fhir.inera.se/ig/1177-on-fhir/ImplementationGuide/inera.fhir.1177-on-fhir",
  "group": [{
    "source": "[kodsystem för categorization i riv:clinicalprocess:healthcond:actoutcome]",
    "target": "https://fhir.inera.se/ig/1177-on-fhir/ImplementationGuide/inera.fhir.1177-on-fhir",
    "element": [
      { "code": "[mmh]", "target": [{ "code": "https://fhir.inera.se/ig/1177-on-fhir/ActorDefinition/[producent-modravard]", "relationship": "equivalent" }] }
    ]
  }]
}
```

ConceptMapen för `riv:clinicalprocess:healthcond:basic` ser likadan ut, med `[go]` och `[producent-observationer]`.

Tjänstekatalogen har endpointen `https://fhir.vg01.example.org/fhir` för vårdgivaren SE0000000000-VG01, med 1177-on-FHIR i `tk-endpoint-payload-profile` och rollen för mödravård i `tk-endpoint-payload-actor`, båda med version. En registrering med rollens URL utan version och den endpointen tas emot, och den behöver inte göras om när endpointen går över till en nyare version. [Registrering: anrop](Parameters-RegisterRequest.html) visar samma sak för fasta kontakter. En registrering med rollen för mätvärden avvisas om endpointen inte är ansluten med den, och det gör också en registrering från en endpoint som inte finns i katalogen.

Har samma källsystem också en post i EI för GetMaternityMedicalHistory, ger ett uppslag på 1177-on-FHIR och rollen för mödravård både registrets pekare och EI:s pekare med `[mmh]`. En stödtjänst som kan FHIR väljer den med `endpoint`. Ett uppslag med bara 1177-on-FHIR:s URL ger EI:s pekare för båda kontrakten, och för andra kontrakt som IG:ns ConceptMaps mappar. Ett uppslag med tjänstedomänen och `[mmh]` ger bara EI:s pekare, eftersom kopplingen bara går från EI till FHIR.

En tjänste-IG för NPÖ, med en roll för hela IG:n, skulle i stället mappa båda kontrakten, och kontrakt från fler domäner, till samma roll med `source-is-narrower-than-target`. Ett uppslag med IG:ns URL ger då EI:s pekare för alla dessa kontrakt.
