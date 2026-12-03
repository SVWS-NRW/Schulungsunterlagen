/* =====================================================================
   KAoA-Daten nachtragen - SCHRITT 2 von 2: Import
   =====================================================================

   WAS MACHT DIESE DATEI?
   Sie trägt die in Schritt 1 erzeugten KAoA-Datensätze in das
   PRODUKTIVSCHEMA ein. Es werden nur NEUE Zeilen in die Tabelle
   SchuelerKAoADaten eingefügt. Nichts wird geändert oder gelöscht.

   VORBEDINGUNGEN
   - BACKUP des Produktivschemas ist erstellt.
   - Niemand arbeitet gerade in Schild3 (Schild3 und Webclient schließen).
   - Du führst diese Datei im PRODUKTIVSCHEMA aus, mit dessen DB-Benutzer.

   ABLAUF
   A. Teil 1 (unten) ausführen. Er startet eine Transaktion und merkt sich
      die nächste freie ID.
   B. Die Anweisungen aus Schritt 1 an der markierten Stelle einfügen und
      ausführen (als Skript, alle Anweisungen nacheinander,
      in DBeaver: Alt+X).
   C. Teil 3 ausführen. Er zeigt "erwartet" und "angelegt" und die
      neuen Datensätze mit Schüler, Schuljahr und Abschnitt.
   D. PRÜFEN:
        - angelegt = erwartet: alles in Ordnung.
        - angelegt < erwartet: Für einige Datensätze gab es keinen passenden
          Lernabschnitt im Produktivschema (oder sie existierten schon).
          Die Liste in Teil 3 zeigt, welche angelegt wurden.
        - Fehlermeldung (z.B. Fremdschlüssel): Es wurde nichts dauerhaft
          gespeichert. ROLLBACK; ausführen, Fehler melden.
   E. Wenn alles passt:  COMMIT;
      Wenn nicht:         ROLLBACK;   (macht alles rückgängig)

   WICHTIG: Alle Teile in DERSELBEN Sitzung (gleiches SQL-Fenster) ausführen.
   Ohne COMMIT wird beim Schließen der Sitzung alles zurückgenommen.
   ===================================================================== */


/* ---------------------------------------------------------------------
   TEIL 1: Transaktion starten und nächste ID bestimmen
   --------------------------------------------------------------------- */
START TRANSACTION;

/* KONTROLLE 1: In welchem Schema läuft dieses Skript? Es MUSS das
   PRODUKTIVSCHEMA sein (nicht das Quellschema aus Schritt 1).
   In DBeaver: oben in der Symbolleiste "Aktives Schema" prüfen. */
SELECT DATABASE() AS aktuelles_schema,
       (SELECT COUNT(*) FROM SchuelerKAoADaten) AS kaoa_eintraege_vorher;

/* Nächste freie ID: größte vorhandene ID oder Stand in Schema_Autoinkremente,
   was größer ist. Der SVWS-Server vergibt IDs über diese Tabelle (nicht per
   Autoincrement). */
SET @start = (
    SELECT GREATEST(
        COALESCE((SELECT MAX(ID) FROM SchuelerKAoADaten), 0),
        COALESCE((SELECT MaxID FROM Schema_Autoinkremente WHERE NameTabelle = 'SchuelerKAoADaten'), 0)
    )
);
SET @id = @start;


/* ---------------------------------------------------------------------
   TEIL 2: HIER die Ausgabe aus Schritt 1 einfügen
   (alles ab der Zeile "Erzeugt am ..." bis zur letzten Zeile "SET @id = ...")
   --------------------------------------------------------------------- */

-- >>> EINFÜGEN <<<


/* ---------------------------------------------------------------------
   TEIL 3: Auswertung und Fortschreiben der ID-Vergabe
   --------------------------------------------------------------------- */

/* Der SVWS-Server soll die nächsten IDs nach den neu angelegten vergeben. */
INSERT INTO Schema_Autoinkremente (NameTabelle, MaxID)
SELECT 'SchuelerKAoADaten', @id
WHERE @id > @start
ON DUPLICATE KEY UPDATE MaxID = GREATEST(MaxID, @id);

/* Ergebnis: erwartet gegenüber angelegt */
SELECT @erwartet AS erwartet, (@id - @start) AS angelegt,
       DATABASE() AS aktuelles_schema,
       CASE
         WHEN LOWER(DATABASE()) = LOWER(@quelle)
           THEN 'FEHLER: Sie sind im QUELLSCHEMA! ROLLBACK; ausführen und im Produktivschema neu starten.'
         WHEN @id = @start
           THEN 'Nichts angelegt. Schema richtig? Lernabschnitte vorhanden? Oder schon eingetragen? ROLLBACK;'
         ELSE 'NOCH NICHT GESPEICHERT! Bei passenden Zahlen jetzt COMMIT; ausführen, sonst ROLLBACK;'
       END AS hinweis;

/* Die neu angelegten Datensätze zur Kontrolle */
SELECT k.ID, s.Name, s.Vorname, j.Jahr, j.Abschnitt, k.Jahrgang,
       k.KategorieID, k.MerkmalID, k.ZusatzmerkmalID, k.Bemerkung
FROM SchuelerKAoADaten k
JOIN SchuelerLernabschnittsdaten a ON a.ID = k.Abschnitt_ID
JOIN Schuljahresabschnitte j ON j.ID = a.Schuljahresabschnitts_ID
JOIN Schueler s ON s.ID = a.Schueler_ID
WHERE k.ID > @start
ORDER BY k.ID;

-- =====================================================================
-- JETZT ENTSCHEIDEN. Bis hier ist NICHTS dauerhaft gespeichert.
-- Die Datensätze sind nur in dieser Sitzung sichtbar.
--
-- Zahlen passen (angelegt = erwartet):
--   Das "-- " vor der Zeile COMMIT unten entfernen und NUR diese Zeile
--   ausführen (DBeaver: Zeile markieren, Strg+Enter), im selben SQL-Fenster.
-- Zahlen passen nicht oder Fehler:
--   Stattdessen die Zeile ROLLBACK ausführen.
-- Danach kontrollieren, ob wirklich gespeichert wurde:
--   SELECT COUNT(*) FROM SchuelerKAoADaten
-- =====================================================================
-- COMMIT;
-- ROLLBACK;

SELECT 'Noch nichts gespeichert. Jetzt COMMIT oder ROLLBACK ausführen (siehe Kommentar im Skript).' AS naechster_schritt;                             */
