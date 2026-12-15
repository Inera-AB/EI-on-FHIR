# CapabilityStatement - EI-on-FHIR: FHIR-API för engagemangsindex v0.1.0

## CapabilityStatement

IG:n definierar ett CapabilityStatement med `kind = requirements`:

| | | |
| :--- | :--- | :--- |
| [EI-on-FHIR server](CapabilityStatement-IneraEngagementIndexServer.md) | Server | Operationerna`$locate`,`$changes`,`$register`och`$unregister`på systemnivå |

Kraven anges per operation med extension `capabilitystatement-expectation`. API:et har inga resurser, så CapabilityStatementet listar bara operationer. Operationerna definieras i OperationDefinitions:

| | |
| :--- | :--- |
| [Uppslag](OperationDefinition-locate.md) | SHALL |
| [Ändringsflöde](OperationDefinition-changes.md) | SHALL |
| [Registrering](OperationDefinition-register.md) | SHALL |
| [Avregistrering](OperationDefinition-unregister.md) | SHALL |

Klienterna har inga egna CapabilityStatements; deras behörigheter beskrivs under [Säkerhet och loggning](security.md). Samma krav finns som [OpenAPI-beskrivning](ei-on-fhir-openapi.json). Använd den, inte den OpenAPI-fil som IG Publisher genererar av CapabilityStatement; se [Nedladdningar](downloads.md).

