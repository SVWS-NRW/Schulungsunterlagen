# Hier kommt dein SVWS-Hack der Woche


Wusstest du schon, dass in manchen Datenbanken der Abschnitt 2027/28.1 noch nicht existiert? 


In den meisten Fällen ist dieser nach der Migration bereits vorhanden. Dennoch kommen immer wieder Rückmeldungen, dass der Abschnitt 2027/28.1 fehlt.

## Woran erkenne ich, dass der Abschnitt fehlt?

In **Schild3** sieht man das unter Verwaltung/allgemeine Angaben. Ist hier der Abschnitt 2027/28.1 nicht in der Auswahl enthalten, so fehlt er:

|![Abschnittsübersicht in Schild3](./graphics/svwstipp_fehlenderAbschnitt1.png)  |
|---------------|

Im **SVWS-Server** findest du die Info unter Schule:
|![Abschnittsübersicht in SVWS-Server](./graphics/svwstipp_fehlenderAbschnitt2.png)  |
|---------------|

## Welche Konsequenzen hat der fehlende Abschnitt?

+ Neuaufnahmen können nicht über einen Import hinzugefügt werden. Es kommt beim Import zu einer Fehlermeldung.

+ Es kann zu einer Fehlermeldung im Client kommen:    
 Beispielsweise beim Exportversuch von Daten aus dem fehlenden Abschnitt oder beim Versuch, Daten in dem Abschnitt anzulegen (z.B. Klausuren)
Es erscheint ein fetch Fehler: Fetch failed for GET: …/gost/....../abiturjahrgang/2030/halbjahr/0/....    

  Die Meldung im Client nennt keinen Grund. Im Pfad stehen manchmal Jahr und Halbjahr, die in der Zukunft liegen.Die eigentliche Information sieht man nur im Serverlog: "Noch kein Schuljahresabschnitt für den Abiturjahrgang 2030 und das Halbjahr EF.1 definiert."

  Hinweis: Bisher konnte ich die Fehlermeldung im SVWS-Client nicht 100 prozentig reproduzieren. Ich gehe davon aus, dass in den Folgeversionen vom SVWS-Server diesbezüglich noch Anpassungen folgen.   


## Lösung: Wie kann ich den fehlenden Abschnitt anlegen? 

Das geht derzeit nur über einen Umweg in Schild3: 

Lege einfach eine Neuaufnahme für diesen Abschnitt an. Somit wird der fehlende Abschnitt automatisch ergänzt:

|![Neuaufnahme anlegen](./graphics/svwstipp_fehlenderAbschnitt3.png)  |
|---------------|


Der angelegt Schüler, kann anschließend wieder gelöscht werden. 

:back: [Zurück zu den Tipps der Woche](./../index.md)   