# Versionshistorik - EI-on-FHIR: FHIR-API för engagemangsindex v0.1.0

## Versionshistorik

Den här sidan beskriver vad som har ändrats i varje version. Listan över alla publicerade versioner nås via länken i bannern överst på varje sida.

-------

### [0.1.0] — opublicerad

#### Features

* Första utkastet av EI-on-FHIR: ett pekar-API i FHIR R5 ovanpå dagens engagemangsindex, med NHS Englands National Record Locator som förebild i vad indexet gör
* Tre användningsfall: stödtjänster som hittar var information finns, synk till eHM:s patientindex, och FHIR-producenter som registrerar engagemang
* Fyra operationer på systemnivå med `Parameters`: `$locate`, `$changes`, `$register` och `$unregister`, alla med POST
* Pekaren som tupel: patient, tjänst, aktör, endpoint eller logisk adress, vårdgivare, källsystem och tidpunkt
* Vårdgivaren härleds av indexet, och härledningen görs om när HSA ändras
* Ändringsflöde med cursor, där borttagna pekare syns via en borttagslogg i EI
* Tjänst och aktör: tjänstedomän och categorization från EI, IG:n och ActorDefinition från registret, med canonical URL som i tjänstekatalogen men utan version
* Registreringar verifieras mot de roller som endpointen är ansluten med i tjänstekatalogen
* OpenAPI-beskrivning för tjänster utan FHIR-verktyg, genererad från OperationDefinitions och exemplen. IG Publishers egen OpenAPI-fil gäller inte för API:et
* CapabilityStatement för EI-on-FHIR som server
* Patientåtkomst via 1177 beskriven som trolig utökning, utan ändring av API:et
* Kopplingen mellan EI och FHIR görs per kontrakt och bara från EI till FHIR, och bara för kontrakt som finns i båda världarna
* `service` är tjänste-IG:n, som 1177-on-FHIR, inte en domän-IG. Exemplen bygger på 1177-on-FHIR och JoL-on-FHIR, och kopplingen exemplifieras med GetObservations och GetMaternityMedicalHistory, som båda blir Observation med olika profiler

