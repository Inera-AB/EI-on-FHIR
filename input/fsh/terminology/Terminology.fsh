CodeSystem: IneraPointerChangeCodeSystem
Id: IneraPointerChangeCodeSystem
Title: "Kodsystem för ändringar av pekare"
Description: "Hur en pekare har ändrats, i ändringsflödet från $changes."
* insert IneraMetadata(IneraPointerChangeCodeSystem)
* ^caseSensitive = true
* ^content = #complete
* #added "Tillkommen" "Pekaren har tillkommit, eller fått ny vårdgivare när härledningen gjorts om."
* #removed "Borttagen" "Pekaren har tagits bort, eller fått ny vårdgivare när härledningen gjorts om. En borttagen pekare har samma värden som när den tillkom."

ValueSet: IneraPointerChangeValueSet
Id: IneraPointerChangeValueSet
Title: "Ändringar av pekare"
Description: "Alla koder i kodsystemet för ändringar av pekare."
* insert IneraMetadata(IneraPointerChangeValueSet)
* include codes from system IneraPointerChangeCodeSystem
