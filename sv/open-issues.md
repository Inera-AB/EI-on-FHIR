# Öppna frågor - EI-on-FHIR: FHIR-API för engagemangsindex v0.1.0

## Öppna frågor

Följande frågor är inte avgjorda. Svaren kan ändra API:et eller arkitekturen.

### Engagemangsindex

* **Åtkomst till EI:s data.** SAD:en föreslår att API:et läser EI:s databas, eller en läsreplika, som ett nytt gränssnitt i det nationella EI. Kan EI:s förvaltning ta det åtagandet, och vilken last tål databasen?
* **Borttagslogg.** Behåller EI borttagna poster i dag? Om inte behövs en borttagslogg i EI. Hur länge ska den sparas? Lagringstiden avgör hur gammal en cursor i `$changes` får vara.
* **Fältlistan.** Mappningen ska stämmas av mot tjänstekontraktsbeskrivningen för `riv:itintegration:engagementindex`.
* **Tidszon.** Bekräfta att EI:s tidsstämplar är svensk tid.

### Vårdgivaren

* **HSA.** Finns ett attribut i HSA för ansvarig vårdgivare, eller måste indexet gå uppåt i trädet?
* **Andel utan vårdgivare.** Hur stor andel av posterna i EI har källsystemets HSA-id i dataController, och hur många källsystem betjänar flera vårdgivare?

### Tjänster, aktörer och katalogen

* **Extensionen för roller.** Tjänstekatalogen har ett förslag på extensionen `tk-endpoint-payload-actor` på `Endpoint.payload` ([PR #20](https://github.com/Inera-AB/tjanstekatalog/pull/20)). En federationsmedlemskatalog behöver använda samma extension.
* **Anslutning per roll.** Hur ser anslutningsprocessen ut när en endpoint ansluts med en roll, till exempel test mot rollens CapabilityStatement?
* **Roller i 1177-on-FHIR.** IG:n har ett CapabilityStatement för producenter av fasta kontakter men ingen ActorDefinition. Vilka roller ska den publicera, och behöver GetCareManagers en ConceptMap, det vill säga finns kontraktets engagemang i EI?
* **En tjänste-IG per konsumenttjänst.** Får NPÖ en egen tjänste-IG bredvid 1177-on-FHIR, med roller för samma information, registrerar en källa en pekare per tjänste-IG för samma uppgifter. Ska pekaren i stället gälla en roll som flera tjänste-IG:er delar, eller en informationsmängd?
* **FHIR-endpoints i tjänstekatalogen.** Hur registrerar en vårdgivare sin FHIR-endpoint för en tjänst?

### Register för FHIR-producenter

* **Koppling mellan klient och källsystem.** Hur binds en producents klient till dess källsystem (HSA-id)?
* **Avstämning för producenter.** Behöver producenterna kunna hämta sina egna pekare för att stämma av mot sitt källsystem?
* **Prenumeration.** Vilka producenter stöder prenumeration, och vilken topic ska indexet prenumerera på?

### Synk till eHM:s patientindex

* **Uppdrag.** Hur ger vårdgivarna Inera i uppdrag att rapportera till patientindexet för deras räkning, och räcker det för att använda EI:s information för det ändamålet?
* **eHM:s API.** Hur rapporteras och tas uppgifter bort i patientindexet, och hur identifieras ett journalsystem?

### Säkerhet

* **Behörighet i token.** Hur uttrycks klientroll och producentens källsystem i token, när API:et inte har resurser som SMART:s scopes kan avse?
* **Auktoriseringstjänst.** Vilken av Ineras auktoriseringstjänster utfärdar token till stödtjänsterna i samverkansinfrastrukturen?

### Trolig utökning: patientåtkomst

* **Ändamål.** Får 1177 använda pekarna för att anpassa invånarens upplevelse, och vad gäller om 1177 visar något som bara bygger på pekarna?
* **Klientroll för invånartjänster.** Hur uttrycks den inloggade invånaren, och dem hen företräder som ombud eller vårdnadshavare, i token?
* **Fördröjd visning.** Hur undviks att en pekare avslöjar uppgifter som invånaren ännu inte får se?

### IG:n

* **Paket-id och canonical.** IG:n har tagit över paket-id och canonical från den arkiverade FHIR-EI-specen (branchen `arkiv/fhir-ei-vision`), som aldrig publicerades. Ska en framtida bredare IG få egna?
* **Vy för EURIDICE.** Behöver konsumenter enligt EU:s Health Data API fråga indexet med IHE MHD? I så fall kan en vy med `DocumentReference` läggas ovanpå pekar-API:t.

