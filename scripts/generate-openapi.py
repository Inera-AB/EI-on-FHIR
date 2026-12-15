#!/usr/bin/env python3
"""Generate the IG's OpenAPI description from what SUSHI has generated.

The description is for clients without FHIR tooling. It is built from the
OperationDefinitions (operation descriptions) and the Parameters examples
(request and response examples) in fsh-generated/resources, and from
sushi-config.yaml (version and canonical). Run SUSHI first:

    sushi .
    python3 scripts/generate-openapi.py          # writes the file
    python3 scripts/generate-openapi.py --check  # fails if the file is stale

The file is written to input/images/, so IG Publisher publishes it with the
IG and the shared build workflows need no changes. Commit it together with
the FSH changes it reflects; CI runs --check.

Only the Python standard library is used.
"""
import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESOURCES = ROOT / "fsh-generated" / "resources"
OUTPUT = ROOT / "input" / "images" / "ei-on-fhir-openapi.json"

LICENSE_URLS = {"CC0-1.0": "https://creativecommons.org/publicdomain/zero/1.0/"}

# Operation code -> (summary, client roles, request example, response example, extra error codes).
# Client roles are not part of the OperationDefinitions; they are described on the IG page
# "Säkerhet och loggning" (input/pagecontent/security.md).
OPERATIONS = {
    "locate": ("Uppslag", "stödtjänst, synktjänst", "LocateRequest", "LocateResponse", []),
    "changes": ("Ändringsflöde", "synktjänst", "ChangesRequest", "ChangesResponse", ["410"]),
    "register": ("Registrering", "producent", "RegisterRequest", "RegisterResponse", ["422"]),
    "unregister": ("Avregistrering", "producent", "UnregisterRequest", "UnregisterResponse", ["422"]),
}


def sushi_config(key):
    text = (ROOT / "sushi-config.yaml").read_text(encoding="utf-8")
    m = re.search(rf"^{key}:\s*(.+?)\s*$", text, re.M)
    if not m:
        sys.exit(f"{key} saknas i sushi-config.yaml")
    return m.group(1).strip("\"'")


def resource(name):
    path = RESOURCES / f"{name}.json"
    if not path.exists():
        sys.exit(f"{path.relative_to(ROOT)} saknas. Kör sushi . först.")
    return json.loads(path.read_text(encoding="utf-8"))


def example(name):
    d = resource(f"Parameters-{name}")
    d.pop("id", None)
    d.pop("meta", None)
    return d


def operation(code, canonical):
    summary, roles, req, res, extra = OPERATIONS[code]
    opdef = resource(f"OperationDefinition-{code}")
    if opdef.get("code") != code or not opdef.get("system") or opdef.get("type") or opdef.get("instance"):
        sys.exit(f"OperationDefinition-{code} är inte en operation på systemnivå med koden {code}")
    error = {"$ref": "#/components/responses/Error"}
    responses = {
        "200": {"description": "Parameters", "content": {"application/fhir+json": {
            "schema": {"$ref": "#/components/schemas/Parameters"}, "example": example(res)}}},
        **{status: error for status in ["400", "401", "403", *extra, "429", "503"]},
    }
    return {"post": {
        "operationId": code,
        "summary": summary,
        "description": f"{opdef['description']}\n\nKlientroller: {roles}. Formell definition: "
                       f"{canonical}/OperationDefinition-{code}.html",
        "security": [{"smartBackendServices": []}],
        "requestBody": {"required": True, "content": {"application/fhir+json": {
            "schema": {"$ref": "#/components/schemas/Parameters"}, "example": example(req)}}},
        "responses": responses,
    }}


def build():
    canonical = sushi_config("canonical").rstrip("/")
    return {
        "openapi": "3.0.3",
        "info": {
            "title": "EI-on-FHIR pekar-API",
            "version": sushi_config("version"),
            "license": {"name": sushi_config("license"), "url": LICENSE_URLS.get(sushi_config("license"), "")},
            "description": "Pekar-API ovanpå engagemangsindex. Fyra operationer på systemnivå, alla med POST, "
                           "så att patientens identitet bara förs i anropets kropp. Anrop och svar är FHIR "
                           "Parameters: en lista med namn och värden, där en pekare är en parameter med delar "
                           f"(part). Implementation Guide: {canonical}/",
        },
        "servers": [{"url": "https://ei.example.org/fhir", "description": "Exempel"}],
        "paths": {f"/${code}": operation(code, canonical) for code in OPERATIONS},
        "components": {
            "securitySchemes": {"smartBackendServices": {
                "type": "oauth2",
                "description": "SMART Backend Services: klienten autentiserar sig med en signerad JWT "
                               "(private_key_jwt) och får en åtkomsttoken med systembehörigheter.",
                "flows": {"clientCredentials": {"tokenUrl": "https://auth.example.org/token", "scopes": {}}},
            }},
            "responses": {"Error": {
                "description": "Fel, med en OperationOutcome",
                "content": {"application/fhir+json": {"schema": {"$ref": "#/components/schemas/OperationOutcome"}}},
            }},
            "schemas": {
                "Parameters": {"type": "object", "required": ["resourceType"], "properties": {
                    "resourceType": {"type": "string", "enum": ["Parameters"]},
                    "parameter": {"type": "array", "items": {"$ref": "#/components/schemas/Parameter"}},
                }},
                "Parameter": {
                    "type": "object", "required": ["name"],
                    "description": "Ett namn och ett värde, eller delar (part). Vilka namn och värdetyper som "
                                   "gäller står i operationens OperationDefinition.",
                    "properties": {
                        "name": {"type": "string"},
                        "valueUri": {"type": "string"},
                        "valueUrl": {"type": "string"},
                        "valueString": {"type": "string"},
                        "valueCode": {"type": "string"},
                        "valueInstant": {"type": "string", "format": "date-time"},
                        "valueInteger": {"type": "integer"},
                        "valueBoolean": {"type": "boolean"},
                        "valueIdentifier": {"$ref": "#/components/schemas/Identifier"},
                        "part": {"type": "array", "items": {"$ref": "#/components/schemas/Parameter"}},
                    },
                },
                "Identifier": {"type": "object", "required": ["system", "value"], "properties": {
                    "system": {"type": "string", "description": "urn:oid:1.2.752.29.4.19 för HSA-id; "
                               "http://electronichealth.se/identifier/personnummer eller "
                               "http://electronichealth.se/identifier/samordningsnummer för patienten"},
                    "value": {"type": "string"},
                }},
                "OperationOutcome": {"type": "object", "required": ["resourceType", "issue"], "properties": {
                    "resourceType": {"type": "string", "enum": ["OperationOutcome"]},
                    "issue": {"type": "array", "items": {"type": "object", "required": ["severity", "code"],
                                                         "properties": {
                        "severity": {"type": "string"},
                        "code": {"type": "string"},
                        "diagnostics": {"type": "string"},
                    }}},
                }},
            },
        },
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--check", action="store_true",
                        help="kontrollera att den incheckade filen är aktuell, utan att skriva")
    args = parser.parse_args()
    text = json.dumps(build(), ensure_ascii=False, indent=2) + "\n"
    rel = OUTPUT.relative_to(ROOT)
    if args.check:
        current = OUTPUT.read_text(encoding="utf-8") if OUTPUT.exists() else ""
        if current != text:
            sys.exit(f"{rel} är inte aktuell. Kör sushi . och python3 scripts/generate-openapi.py, och checka in filen.")
        print(f"{rel} är aktuell.")
        return
    OUTPUT.write_text(text, encoding="utf-8")
    print(f"Skrev {rel}.")


if __name__ == "__main__":
    main()
