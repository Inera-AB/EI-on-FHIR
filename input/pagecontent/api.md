API:et har fyra operationer på systemnivå. Alla anropas med `POST [base]/$[operation]` och tar emot och returnerar `Parameters`. API:et har inga resurser att läsa eller söka. De formella kraven finns i [CapabilityStatement för EI-on-FHIR](CapabilityStatement-IneraEngagementIndexServer.html).

| Operation | Användningsfall | Indata | Utdata | Motsvarighet i EI |
|---|---|---|---|---|
| [`$locate`](OperationDefinition-locate.html) | 1 | `patient`, och valfritt `service`, `actor`, `careProvider` | Pekarna som matchar | FindContent |
| [`$changes`](OperationDefinition-changes.html) | 2 | Valfritt `cursor`, `service`, `count` | Tillkomna och borttagna pekare, ny `cursor`, `more` | – |
| [`$register`](OperationDefinition-register.html) | 3 | `patient`, `service`, `actor`, `endpoint`, `sourceSystem`, `lastUpdated` | Pekaren som den sparats | Update |
| [`$unregister`](OperationDefinition-unregister.html) | 3 | `patient`, `service`, `actor`, `endpoint` | `removed` | Update med deleteFlag |
{:.grid}

- **POST överallt.** Patientens personnummer förs bara i anropets kropp, aldrig i en URL som hamnar i loggar hos proxyer.
- **Utan FHIR-stöd.** `Parameters` är JSON med namn och värden. IG:n publicerar en [OpenAPI-beskrivning](ei-on-fhir-openapi.json) med exempel, så att tjänster utan FHIR-verktyg kan anropa API:et. Den OpenAPI-fil som IG Publisher själv genererar av CapabilityStatement anger GET för uppslag och ska inte användas; se [Nedladdningar](downloads.html).
- **Inga hela resurser.** Ett svar bär bara pekarna. Det som gäller en endpoint, som adress, organisation och vad den stöder, finns i tjänstekatalogen och i endpointens CapabilityStatement.

Fälten i en pekare beskrivs under [Pekaren](pointer.html).

---

### Uppslag: $locate

```
POST [base]/$locate
Content-Type: application/fhir+json

{ "resourceType": "Parameters", "parameter": [
  { "name": "patient", "valueIdentifier": { "system": "http://electronichealth.se/identifier/personnummer", "value": "191212121212" } },
  { "name": "careProvider", "valueIdentifier": { "system": "urn:oid:1.2.752.29.4.19", "value": "SE0000000000-VG01" } } ] }
```

Flera värden för samma parameter kombineras med eller, och olika parametrar med och. `service` och `actor` jämförs utan version. Anger uppslaget en version utesluts bara pekare med en annan version; se [Pekaren](pointer.html#versioner). Ett uppslag utan `service` ger alla pekare för patienten. En konsument som vill hämta allt, som NPÖ, frågar sedan varje källa vad den har; se [Tjänster och aktörer](services-and-actors.html#tjänster-som-hämtar-allt). Ett uppslag med `careProvider` ger inte pekare som saknar härledd vårdgivare.

För kontrakt som finns både i EI och i en FHIR-IG ger ett uppslag med IG och ActorDefinition också EI:s pekare för de kontrakt som IG:ns ConceptMaps mappar dit. Kopplingen går bara från EI till FHIR, så ett uppslag med tjänstedomän och categorization ger bara EI:s pekare. Pekarna behåller sin egen form i svaret. Se [Tjänster och aktörer](services-and-actors.html).

Se exemplen [Uppslag: anrop](Parameters-LocateRequest.html) och [Uppslag: svar](Parameters-LocateResponse.html).

### Ändringsflöde: $changes

Ändringsflödet ger alla pekare från EI och registret, och därefter de pekare som tillkommit eller tagits bort, i den ordning ändringarna skedde. Varje pekare har `change` = `added` eller `removed`.

| Steg | Anrop | Svar |
|---|---|---|
| Grundladdning | Utan `cursor` | Aktuella pekare som `added`, en `cursor` och `more` = `true` så länge det finns fler |
| Fortsatt grundladdning | Med senaste `cursor` | Nästa sida |
| Löpande | Med senaste `cursor` | Ändringar sedan dess, också de som skedde under grundladdningen. `more` = `false` när klienten är ikapp |
{:.grid}

- `cursor` är ogenomskinlig. Klienten sparar den först när den har behandlat sidan, så att ett avbrott bara leder till att samma ändringar kommer igen. Behandlingen ska därför vara idempotent.
- `count` anger högsta antal pekare per svar. Servern kan ge färre.
- `service` avgränsar flödet. Klienten använder samma avgränsning med en och samma cursor.
- En cursor som är äldre än borttagsloggens lagringstid avvisas med `410 Gone`. Klienten gör då en ny grundladdning.
- En borttagen pekare har samma värden som när den tillkom. En pekare som får ny vårdgivare när härledningen görs om kommer som `removed` med den gamla och `added` med den nya.

Se exemplen [Ändringsflöde: anrop](Parameters-ChangesRequest.html) och [Ändringsflöde: svar](Parameters-ChangesResponse.html).

### Registrering: $register

En FHIR-producent registrerar att dess källsystem har information om en patient inom en tjänst. `service` och `actor` anges med canonical URL utan version, utom när tjänstens IG kräver version. En pekare i registret identifieras av `patient`, `service`, `actor` och `endpoint`: finns den redan uppdateras den, annars skapas den. När endpointen går över till en nyare version av IG:n behöver pekarna inte registreras om. Svaret är pekaren som den sparats, med vårdgivaren.

API:et kontrollerar:

| Kontroll | Regel |
|---|---|
| Källsystem | `sourceSystem` är det källsystem som klienten är registrerad för |
| Endpoint | `endpoint` finns i tjänstekatalogen eller en federationsmedlemskatalog |
| Tjänst | Endpointen stöder IG:n i `service`, i någon version eller i den version som anges, enligt extensionen `tk-endpoint-payload-profile` på `Endpoint.payload` |
| Roll | Endpointen är ansluten med rollen i `actor`, enligt extensionen `tk-endpoint-payload-actor` på `Endpoint.payload` i katalogen. `actor` krävs när tjänstens IG har ActorDefinitions |
| Vårdgivare | Endpointens organisation hör till en vårdgivare i HSA. Vårdgivaren blir pekarens `careProvider` |
{:.grid}

En registrering som bryter mot en kontroll avvisas med `422 Unprocessable Entity`; se [Felhantering](error-handling.html). Se exemplen [Registrering: anrop](Parameters-RegisterRequest.html) och [Registrering: svar](Parameters-RegisterResponse.html).

I stället för `$register` kan indexet fylla registret genom att prenumerera på tjänstens topic hos en producent som stöder prenumeration. Det ger samma pekare och samma kontroller.

### Avregistrering: $unregister

En FHIR-producent tar bort en av sina pekare, identifierad som i `$register`, när källan inte längre har information om patienten inom tjänsten. Producenten kan bara ta bort pekare för sitt eget källsystem. Anropet är idempotent: finns ingen sådan pekare blir svaret `removed` = `false`. Pekare från EI kan inte tas bort via API:et.

Se exemplen [Avregistrering: anrop](Parameters-UnregisterRequest.html) och [Avregistrering: svar](Parameters-UnregisterResponse.html).
