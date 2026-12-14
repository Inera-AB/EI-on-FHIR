# Synk till eHM:s patientindex - EI-on-FHIR: FHIR-API för engagemangsindex v0.1.0

## Synk till eHM:s patientindex

En synktjänst använder ändringsflödet för att förse eHM:s patientindex (PDI) för vårdgivarnas räkning, utifrån befintlig data i EI och EI-on-FHIR:s register. Sidan beskriver hur synktjänsten använder API:et. eHM:s API för patientindexet är inte specificerat än och beskrivs inte här.

Synken förutsätter att vårdgivarna har gett Inera i uppdrag att rapportera till patientindexet för deras räkning; se [Öppna frågor](open-issues.md).

Synken är också en förutsättning för EHDS-bryggan. Externa konsumenter hittar vårdgivaren i PDI och bryggans endpoint i NTK, så en vårdgivare som inte finns i PDI går inte att nå via bryggan.

### Vad patientindexet innehåller

Enligt promemorian S2026/01360 innehåller patientindexet patientens identitet, vårdgivarens organisationsnummer, vilket journalsystem som har uppgifter om patienten och vårdgivarens elektroniska kontaktuppgifter. Det anger inte vårdenhet, tjänst eller informationsmängd. Flera pekare motsvarar därför en uppgift i patientindexet.

| | |
| :--- | :--- |
| Patientens identitet | `patient` |
| Vårdgivarens organisationsnummer | `careProvider`, som indexet har härlett. Organisationsnumret hämtas i HSA eller tjänstekatalogen |
| Journalsystem | `sourceSystem`(HSA-id). Hur eHM vill identifiera journalsystem är inte bestämt |
| Elektroniska kontaktuppgifter | Tjänstekatalogen, inte EI |

Pekare utan `careProvider` rapporteras inte. Indexet lägger dem i en kö för manuell hantering och följer upp andelen; se [Pekaren](pointer.md#härledning-av-vårdgivaren).

### Flöde

| | | |
| :--- | :--- | :--- |
| Grundladdning | `$changes`utan`cursor`, därefter med den`cursor`som kommer tillbaka | Tills`more`är`false` |
| Löpande synk | `$changes`med senaste`cursor`, varje synkintervall | Cursorn sparas först när sidan är behandlad. Samma ändring kan komma flera gånger, så behandlingen är idempotent |
| Efter långt avbrott | `$changes`utan`cursor` | När API:et svarar`410 Gone`, eftersom cursorn är äldre än borttagsloggens lagringstid |
| Avstämning | `$changes`utan`cursor` | Med längre intervall jämförs en fullständig grundladdning med patientindexet |

### Aggregering och borttag

Synktjänsten slår ihop pekare per patient, vårdgivare och källsystem:

* Den första pekaren som tillkommer för en kombination ger en ny uppgift i patientindexet.
* När den sista pekaren för en kombination tas bort tas uppgiften bort ur patientindexet.
* Övriga ändringar påverkar inte patientindexet.
* En källa som har både en pekare från EI och en från registret ger samma kombination, och därmed en uppgift.
* När en pekare får ny vårdgivare, efter en omorganisation i HSA, kommer den som borttagen och tillkommen. Uppgiften flyttas då till den nya vårdgivaren.

Synktjänsten behöver därför hålla reda på vilka pekare som ingår i varje kombination. Eftersom en pekare saknar id identifierar synktjänsten den med alla dess fält utom `lastUpdated`, och sparar bara det som krävs för aggregeringen.

