IG:n definierar ett CapabilityStatement med `kind = requirements`:

| CapabilityStatement | Roll | Innehåll |
|---|---|---|
| [EI-on-FHIR server](CapabilityStatement-IneraEngagementIndexServer.html) | Server | Operationerna `$locate`, `$changes`, `$register` och `$unregister` på systemnivå |
{:.grid}

Kraven anges per operation med extension `capabilitystatement-expectation`. API:et har inga resurser, så CapabilityStatementet listar bara operationer. Operationerna definieras i OperationDefinitions:

| OperationDefinition | Krav |
|---|---|
| [Uppslag](OperationDefinition-locate.html) | SHALL |
| [Ändringsflöde](OperationDefinition-changes.html) | SHALL |
| [Registrering](OperationDefinition-register.html) | SHALL |
| [Avregistrering](OperationDefinition-unregister.html) | SHALL |
{:.grid}

Klienterna har inga egna CapabilityStatements; deras behörigheter beskrivs under [Säkerhet och loggning](security.html). Samma krav finns som [OpenAPI-beskrivning](ei-on-fhir-openapi.json). Använd den, inte den OpenAPI-fil som IG Publisher genererar av CapabilityStatement; se [Nedladdningar](downloads.html).
