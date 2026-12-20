# Hem - EI-on-FHIR: FHIR-API för engagemangsindex v0.1.0

## Hem

### EI-on-FHIR

EI-on-FHIR är ett litet pekar-API ovanpå dagens engagemangsindex (EI). Det svarar på var det finns information om en patient: hos vilken endpoint eller logisk adress, inom vilken tjänst, hos vilken vårdgivare och när informationen senast ändrades. API:et gör befintlig EI-information tillgänglig för Ineras interna stödtjänster, till exempel EHDS-bryggan, och för en synktjänst som förser eHM:s patientindex (PDI). En källa som implementerar en tjänsts FHIR-IG i stället för tjänstekontraktet registrerar sina engagemang i EI-on-FHIR:s eget register, så att de syns på samma sätt.

Förebilden är NHS Englands [National Record Locator](https://digital.nhs.uk/services/national-record-locator) (NRL) i vad indexet gör, men inte i hur det uttrycks. En pekare är ingen `DocumentReference`, utan en kort tupel som FHIR-operationer tar emot och returnerar i `Parameters`. Det håller nere overhead och gör API:et enkelt att använda för tjänster utan FHIR-stöd.

> **Status:** utkast. Specifikationen är under arbete och kan ändras utan föregående meddelande. Se [Öppna frågor](open-issues.md).

-------

### Omfattning

IG:n omfattar tre [användningsfall](use-cases.md):

1. **Stödtjänster hittar var information finns.**EHDS-bryggan och andra interna stödtjänster slår upp en patients pekare med`$locate`innan de anropar en källa. Det motsvarar FindContent.
1. **Synk till eHM:s patientindex.**En synktjänst läser alla pekare och därefter alla ändringar med`$changes`, och förser patientindexet med uppgifter om hos vilka vårdgivare en patient har information.
1. **FHIR-producenter registrerar engagemang.**En källa som implementerar en tjänste-IG, till exempel Fasta kontakter i 1177-on-FHIR, registrerar sina pekare med`$register`och tar bort dem med`$unregister`.

För det definierar IG:n:

* [pekaren](pointer.md) och hur den motsvarar fälten i EI, och hur indexet härleder vårdgivaren
* hur [tjänster och aktörer](services-and-actors.md) anges, för tjänstekontrakt och för FHIR-IG:ar
* [API:et](api.md): fyra operationer, med OperationDefinitions och en OpenAPI-beskrivning
* hur API:et används för [synk till eHM:s patientindex](ehm-sync.md)
* [säkerhet och loggning](security.md)

### Utanför omfattningen

* Ändringar i hur källor som implementerar tjänstekontrakten registrerar i EI. De registrerar som i dag med Update.
* Notiser till konsumenter om ändrade pekare. De kan läggas till senare.
* Åtkomst för vårdpersonal och invånare, till exempel via NPÖ eller 1177. Patientåtkomst via 1177 är en trolig utökning, se [Användningsfall](use-cases.md).
* eHM:s eget API för patientindexet. Synktjänsten beskrivs bara som konsument av EI-on-FHIR.
* Hämtning av journalinformation från källorna.

### Arkitektur

Arkitekturen, med alternativ och beslut, beskrivs i [SAD för EI-on-FHIR](https://github.com/Inera-AB/EI-on-FHIR/blob/main/sad/ei-on-fhir-sad.md) i IG:ns repo.

-------

### Målgrupp

* Utvecklare av Ineras interna stödtjänster, till exempel EHDS-bryggan
* Utvecklare av synktjänsten mot eHM:s patientindex
* Leverantörer av källsystem som implementerar en tjänsts FHIR-IG
* Tjänsteägare som publicerar en tjänsts FHIR-IG
* Förvaltare av engagemangsindex och tjänstekatalogen

