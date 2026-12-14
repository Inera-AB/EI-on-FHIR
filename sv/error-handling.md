# Felhantering - EI-on-FHIR: FHIR-API för engagemangsindex v0.1.0

## Felhantering

Fel rapporteras med HTTP-statuskod och en `OperationOutcome` i svarskroppen. En `OperationOutcome` innehåller aldrig uppgifter om patienter.

| | | |
| :--- | :--- | :--- |
| `400 Bad Request` | `invalid` | En parameter saknas, är ogiltig eller har fel typ, till exempel ett uppslag utan`patient` |
| `401 Unauthorized` | `login` | Token saknas eller är ogiltig |
| `403 Forbidden` | `forbidden` | Klienten saknar behörighet för operationen, till exempel`$changes`utan behörighet som synktjänst |
| `403 Forbidden` | `forbidden` | En producent registrerar eller avregistrerar för ett annat källsystem än sitt eget |
| `405 Method Not Allowed` | `not-supported` | Operationen anropas med GET |
| `410 Gone` | `expired` | `$changes`med en cursor som är äldre än borttagsloggens lagringstid. Klienten gör en ny grundladdning |
| `422 Unprocessable Entity` | `business-rule` | Endpointen finns inte i katalogen, stöder inte IG:n i`service`, är inte ansluten med rollen i`actor`, saknar vårdgivare i HSA, eller`actor`saknas fast tjänstens IG har ActorDefinitions |
| `429 Too Many Requests` | `throttled` | Klienten har överskridit sin gräns för anrop |
| `503 Service Unavailable` | `transient` | EI eller katalogen är inte tillgänglig. Klienten försöker igen senare |

Ett uppslag som inte ger några pekare är inget fel: svaret är `200 OK` med en tom `Parameters`. Detsamma gäller `$unregister` för en pekare som inte finns, som svarar `removed` = `false`.

