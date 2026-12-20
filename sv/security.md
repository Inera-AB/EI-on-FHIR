# Säkerhet och loggning - EI-on-FHIR: FHIR-API för engagemangsindex v0.1.0

## Säkerhet och loggning

API:et är bara till för Ineras interna stödtjänster, synktjänsten och källor som registrerar som FHIR-producenter. Alla klienter är system. Ingen klient anropar för en enskild användares räkning, och API:et lämnar inte ut pekare till användare.

### Autentisering

Klienter autentiserar sig enligt [SMART Backend Services](https://hl7.org/fhir/smart-app-launch/backend-services.html): de får en åtkomsttoken med systembehörigheter från Ineras auktoriseringstjänst, med en signerad JWT som klientidentitet. API:et tar bara emot klienter som är registrerade hos auktoriseringstjänsten.

### Behörigheter

| | | |
| :--- | :--- | :--- |
| Stödtjänst | EHDS-bryggan | `$locate` |
| Synktjänst | Synk till eHM:s patientindex | `$locate`och`$changes` |
| Producent | Källsystem som implementerar en tjänste-IG, till exempel Fasta kontakter i 1177-on-FHIR | `$register`och`$unregister`, för det källsystem klienten är registrerad för |

Patientåtkomst via 1177 är en trolig utökning (se [Användningsfall](use-cases.md)). Den kräver en fjärde roll, invånartjänst, som bara får anropa `$locate` för den inloggade invånaren och dem hen företräder som ombud eller vårdnadshavare. 1177 anropar då för en enskild användares räkning, vilket den här versionen av API:et inte tillåter.

API:et har inga resurser, så SMART:s resursbaserade scopes passar inte. Hur klientrollen och producentens källsystem uttrycks i token är en [öppen fråga](open-issues.md).

### Spärr och ändamål

API:et prövar inte spärr eller samtycke. Det gör inte heller dagens engagemangsindex. Den stödtjänst som hämtar journalinformation med hjälp av en pekare ansvarar för spärrprövning och loggning när den lämnar ut informationen. EHDS-bryggan gör det redan, efter att svaret från källsystemet har mappats.

Informationen i EI används för att hitta vart ett anrop ska gå, och användningsfall 1 håller sig till det ändamålet. Användningsfall 2 använder informationen för ett nytt ändamål och förutsätter vårdgivarnas uppdrag; se [Öppna frågor](open-issues.md). Registret är samma slags behandling som EI: vårdgivarnas uppgifter, med Inera som personuppgiftsbiträde.

### Loggning

API:et loggar varje anrop med klientens identitet, tidpunkt, operation och parametrar, inklusive patientens identitet när den anges, och antalet returnerade pekare. Ett anrop till `$changes` loggas med cursorn och antalet pekare, inte med varje patient. Loggarna följs upp av EI:s förvaltning.

### Transport

API:et nås bara med TLS, och bara internt via samverkansinfrastrukturens API-gateway. Patientens identitet förs aldrig i en URL. Ineras generella säkerhetskrav för FHIR-gränssnitt på [FHIR på Inera](https://fhir.inera.se/) gäller.

