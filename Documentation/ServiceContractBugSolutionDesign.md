# PersonDTO Class Documentation

## Overview

List view on Service Contract shows empty screen on edit button click in the List view even for UserProfile Sysadmin only for german selected language:

scA einfügen



Reason is a visability filter on the Record Page "Service Contract - Service Point Contract" for tab "Details" that is set as in screenshot A: 

scB

Solution Error! 

Profile name is automatically translated on System Level and this filter will never be true in german lang. 

Solution Design!

Move the visibility to a permission set instead. 

There seems to be an permission set already just assign this and done!

https://sachsenenergieag--test2.sandbox.my.salesforce-setup.com/lightning/setup/PermSets/0PS9M000007yBo1/summary


DE Variante:

Ticketname: fehlerhafte Ansicht Servicevertrag in Sprache DE

Beschreibung:

User mit Profil Systemadministrator sehen in deutscher Sprache eine leere Bearbeitungsmaske bei Klick auf das Bearbeiten Feld in der Listenansicht des Serviceverträge (Service Contract(s))

SCB

Solution Design
Der Profilname wird auf Systemebene automatisch übersetzt, sodass dieser Filter in der deutschen Sprache niemals als „wahr“ ausgewertet wird.

Diese Filterlogik muss entfernt werden und sollte über Permission Sets gelöst werden.

Hierfür existieren bereits zwei Permissionsets:

Service Contract - Read: https://sachsenenergieag--test2.sandbox.my.salesforce-setup.com/lightning/setup/PermSets/0PS9M000007yBo0/summary
Service Contract - Tab: https://sachsenenergieag--test2.sandbox.my.salesforce-setup.com/lightning/setup/PermSets/0PS9M000007yBo1/summary
