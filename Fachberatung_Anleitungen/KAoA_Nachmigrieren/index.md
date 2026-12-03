# KAoA-Daten nachträglich aus Schild2 nach Schild3/SVWS-Server übernehmen

Bei der Migration der Schild2-Datenbank wurden die KAoA-Daten nicht mit migriert. Dieser Fehler wurde in SVWS-Server 1.5.2 behoben. Schulen, deren Schild2-Datenbank migriert wurde, als die KAoA-Daten wegen des Migrationsfehlers nicht mitkamen, und die inzwischen produktiv in Schild3 arbeiten können die KAoA-Daten nachträglich aus der Schild2-Datenbank in die Schild3-Datenbank übernehmen. Dazu muss die Schild2-Datenbank noch vorhanden sein.

**Vorgehen**     
Die alte Schild2-Datenbank wird mit dem SVWS-Server ab 1.5.2 in ein **zweites, temporäres Schema** migriert. Aus diesem Schema werden nur die KAoA-Datensätze ausgelesen und in das Produktivschema eingefügt. Nichts im Produktivschema wird geändert oder gelöscht, es kommen nur neue Zeilen in `SchuelerKAoADaten` hinzu.

## Vorbereitung
1. **Backup** des Produktivschemas erstellen.
2. In Schild3 und Webclient **niemand arbeiten lassen**.
3. Alte Schild2-Datenbank mit SVWS-Server ab 1.5.2 in ein **neues Schema** migrieren, mit anderem Namen (z.B. `schule_kaoa`). **Nie** ins Produktivschema.

## Schritt 1: Export (im neuen Schema)
**Download** -> [Skript "KAoA nachtragen-Schritt 1 Export.sql"](https://github.com/SVWS-NRW/Schulungsunterlagen/raw/refs/heads/master/Fachberatung_Anleitungen/KAoA_Nachmigrieren/SQLSkripte/KAoA_nachtragen_Schritt1_Export.sql)
1. Im DB-Werkzeug (z.B. DBeaver) mit dem **neuen Schema** verbinden.
2. Das Skript "KAoA nachtragen-Schritt 1 Export.sql" als **eine Abfrage** ausführen:


    ![Schritt 1: Kaoadaten auslesen](./graphics/kaoa_nachtragen_schritt1.png)
3. Alle Zeilen der Spalte `sql` **kopieren**.

## Schritt 2: Import (im Produktivschema)
**Download** -> [Skript "KAoA nachtragen - Schritt 2 Import.sql"](https://github.com/SVWS-NRW/Schulungsunterlagen/raw/refs/heads/master/Fachberatung_Anleitungen/KAoA_nachtragen/KAoA_nachtragen_Schritt2_Import.sql)
1. Mit dem **Produktivschema** verbinden.
2. Das SQL-Skript "KAoA nachtragen - Schritt 2 Import.sql öffnen.    
   Die Zeile `-- >>> EINFÜGEN <<<` durch die in Schritt 1 kopierten Zeilen ersetzen:    

 ![Schritt 2: Ergebnis aus Schritt 1 einfügen](./graphics/kaoa_nachtragen_schritt2.png)
3. Die Datei **als Skript** ausführen. Sie startet eine Transaktion, legt die Datensätze an und zeigt am Ende zwei Auswertungen.
4. Prüfen:
   - `aktuelles_schema` = das **Produktivschema**
   - `angelegt` = `erwartet`
    ![Schritt 2: Ergebnis prüfen](./graphics/kaoa_nachtragen_schritt2Auswertung.png)
5. Alles in Ordnung: In der Datei das `--` vor `COMMIT;` entfernen und **nur diese Zeile** ausführen. **Erst dann sind die Daten gespeichert.**   
   Sonst: `ROLLBACK;` ausführen (macht alles rückgängig):    

    ![Schritt 2: Ergebnis speichern](./graphics/kaoa_nachtragen_schritt2Commit.png)

6. Kontrolle: `SELECT COUNT(*) FROM SchuelerKAoADaten;` und in Schild3 oder im SVWS-Client im Reiter **KAoA** bei einem Schüler nachsehen.