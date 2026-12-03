/* =====================================================================
   KAoA-Daten nachtragen - SCHRITT 1 von 2: Export
   =====================================================================

   WAS MACHT DIESE DATEI?
   Sie liest die KAoA-Daten (Tabelle SchuelerKAoADaten) aus dem Schema,
   in das die alte Schild2-Datenbank NEU migriert wurde (das "Quellschema").
   Sie VERÄNDERT NICHTS. Das Ergebnis ist eine Liste von SQL-Anweisungen
   (eine pro Zeile), die du in Schritt 2 im Produktivschema ausführst.

   WO AUSFÜHREN?
   Im QUELLSCHEMA, mit dem DB-Benutzer dieses Schemas (Benutzername und
   Kennwort stehen in der Schulkonfiguration des SVWS-Servers).
   Es muss kein root-Zugang sein.
   ===================================================================== */

SELECT sql_text AS `sql`
FROM (

    /* Zeile 0: Kopf mit Zähler. @start merkt sich den Stand der ID-Vergabe. */
    SELECT 0 AS o, CONCAT(
        '/* Erzeugt am ', NOW(), ' aus dem Quellschema ', DATABASE(), '. Erwartet: ',
        (SELECT COUNT(*)
           FROM SchuelerKAoADaten k
           JOIN SchuelerLernabschnittsdaten a ON a.ID = k.Abschnitt_ID
           JOIN Schuljahresabschnitte j ON j.ID = a.Schuljahresabschnitts_ID),
        ' Datensätze */') AS sql_text

    UNION ALL
    SELECT 1, CONCAT('SET @erwartet = ',
        (SELECT COUNT(*)
           FROM SchuelerKAoADaten k
           JOIN SchuelerLernabschnittsdaten a ON a.ID = k.Abschnitt_ID
           JOIN Schuljahresabschnitte j ON j.ID = a.Schuljahresabschnitts_ID), ';')

    UNION ALL
    /* Merkt sich den Namen des Quellschemas, damit Schritt 2 prüfen kann,
       dass er nicht versehentlich im Quellschema läuft. */
    SELECT 2, CONCAT('SET @quelle = ', QUOTE(DATABASE()), ';')

    UNION ALL
    /* Je KAoA-Datensatz eine INSERT-Anweisung. QUOTE() maskiert Text korrekt
       und liefert für NULL das Wort NULL. */
    SELECT 10 + k.ID * 2, CONCAT(
        'INSERT INTO SchuelerKAoADaten ',
        '(ID, Abschnitt_ID, Jahrgang, KategorieID, MerkmalID, ZusatzmerkmalID, ',
        'AnschlussoptionID, BerufsfeldID, SBO_Ebene4ID, Bemerkung) ',
        'SELECT @id + 1, a.ID, ',
            QUOTE(k.Jahrgang), ', ', QUOTE(k.KategorieID), ', ', QUOTE(k.MerkmalID), ', ',
            QUOTE(k.ZusatzmerkmalID), ', ', QUOTE(k.AnschlussoptionID), ', ',
            QUOTE(k.BerufsfeldID), ', ', QUOTE(k.SBO_Ebene4ID), ', ', QUOTE(k.Bemerkung), ' ',
        'FROM SchuelerLernabschnittsdaten a ',
        'JOIN Schuljahresabschnitte j ON j.ID = a.Schuljahresabschnitts_ID ',
        'WHERE a.Schueler_ID = ', QUOTE(a.Schueler_ID),
        ' AND j.Jahr = ', QUOTE(j.Jahr),
        ' AND j.Abschnitt = ', QUOTE(j.Abschnitt),
        ' AND a.WechselNr = ', QUOTE(a.WechselNr), ' ',
        /* Nicht doppelt anlegen, falls der Eintrag schon existiert (null-sicherer Vergleich <=>) */
        'AND NOT EXISTS (SELECT 1 FROM SchuelerKAoADaten x WHERE x.Abschnitt_ID = a.ID',
            ' AND x.Jahrgang <=> ', QUOTE(k.Jahrgang),
            ' AND x.KategorieID <=> ', QUOTE(k.KategorieID),
            ' AND x.MerkmalID <=> ', QUOTE(k.MerkmalID),
            ' AND x.ZusatzmerkmalID <=> ', QUOTE(k.ZusatzmerkmalID),
            ' AND x.AnschlussoptionID <=> ', QUOTE(k.AnschlussoptionID),
            ' AND x.BerufsfeldID <=> ', QUOTE(k.BerufsfeldID),
            ' AND x.SBO_Ebene4ID <=> ', QUOTE(k.SBO_Ebene4ID),
            ' AND x.Bemerkung <=> ', QUOTE(k.Bemerkung), ');'
    )
    FROM SchuelerKAoADaten k
    JOIN SchuelerLernabschnittsdaten a ON a.ID = k.Abschnitt_ID
    JOIN Schuljahresabschnitte j ON j.ID = a.Schuljahresabschnitts_ID

    UNION ALL
    /* Direkt danach der Zähler: ROW_COUNT() ist 1, wenn eingefügt wurde, sonst 0 */
    SELECT 11 + k.ID * 2, 'SET @id = @id + ROW_COUNT();'
    FROM SchuelerKAoADaten k
    JOIN SchuelerLernabschnittsdaten a ON a.ID = k.Abschnitt_ID
    JOIN Schuljahresabschnitte j ON j.ID = a.Schuljahresabschnitts_ID

) t
ORDER BY o;
