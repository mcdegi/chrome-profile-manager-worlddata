# Chrome Profile Manager – öffentliche Weltdaten

Der Windows-Server erfasst die öffentlichen Daten für **de258**. Die geplante Aufgabe prüft alle fünf Minuten, ob ein neuer Stundenabruf fällig ist.

## Automatische Reserve

Der [GitHub-Zeitplan](https://github.com/mcdegi/chrome-profile-manager-worlddata/actions/workflows/collect.yml) prüft zur Minute 07, 22, 37 und 52 jeder Stunde das Alter des letzten veröffentlichten Datenstands. GitHub kann geplante Läufe verzögern. Sobald der Stand **älter als zwei Stunden** ist, darf die Reserve übernehmen. Für die nächste Prüfung zählt wieder die Zeit des letzten veröffentlichten Stands. Die Zuständigkeit des Windows-Servers bleibt erhalten.

Alle Sammler beachten dieselbe Abrufsperre in `feeds/de258-attempt.json`. Auch nach einem Fehler gilt mindestens eine Stunde Abstand. Die Reserve prüft das signierte Vorgängerpaket und die Sperre vor jedem Abruf. Erst nach Prüfung des neuen Pakets und der hochgeladenen Dateien aktualisiert sie `feeds/de258.json`. Ein manueller Lauf prüft bei frischem Stand das signierte Paket ohne weitere Spielserver-Abfrage.

## Windows-Server

Das [Serverpaket 0.2.14](https://github.com/mcdegi/chrome-profile-manager-worlddata/releases/tag/server-v0.2.14) ist für Windows x64, PowerShell 5.1 und .NET Framework 4.8+ vorgesehen. Die Anleitung zur [Einrichtung](server/README.txt) beschreibt den verschlüsselten Schlüsseltransfer. Die Besitzmarkierung `feeds/de258-host.json` bleibt für den Windows-Server gesetzt. Der GitHub-Zeitplan bleibt als Reserve aktiviert.

Der Collector 0.2.14 verarbeitet nicht atomare angezeigte Dorfzahlen konservativ
anhand der tatsaechlichen Dorfbesitzer. Unsichere Neustarts bleiben offen;
Signaturen, Punkte-0-Filter und das bestehende Datenformat bleiben erhalten.

Der Manager prüft beim Start und alle fünf Minuten. GitHubs CDN kann den kleinen
Zeiger zusätzlich einige Minuten zwischenspeichern; neue Veröffentlichungen sind
deshalb nicht an jedem Standort sofort sichtbar.

- [Aktuelle Spieler-Neustartliste](https://github.com/mcdegi/chrome-profile-manager-worlddata/releases/latest/download/player-starts.csv)
- [Aktuelles vollständiges Datenpaket](https://github.com/mcdegi/chrome-profile-manager-worlddata/releases/latest/download/worlddata.zip)
- [Historische Stände](https://github.com/mcdegi/chrome-profile-manager-worlddata/releases)

CSV: `player_id,timestamp`, Komma, Unix-Sekunden UTC. Spieler mit 0 Punkten fehlen.
Neue Spieler erhalten ihren ersten Erfassungszeitpunkt. Bestätigte Neustarts ersetzen
die vorherige Zeit. Unentscheidbare Übergänge überschreiben keine bekannte Zeit.
Zeitstempel sind Beobachtungszeiten, keine sekundengenauen Spielaktionen.

Datensnapshots werden 48 Stunden aufbewahrt. Der letzte gültige Gesamtstand samt
Neustartliste und Vergleichszustand bleibt unabhängig davon erhalten. Große Dateien
liegen als Release-Downloads vor; Git enthält nur Workflow, Dokumentation und kleine
Metadaten. Der Collector ist eine fest gepinnte Windows-Binärdatei mit Prüfsumme und
verwendet dieselbe Erkennungslogik wie der Manager. Ein separater Datenschlüssel
signiert die Pakete; im Client liegt ausschließlich der öffentliche Prüfschlüssel.

Quellen: öffentliche Dateien unter `https://de258.die-staemme.de/map/` sowie die
öffentlichen Weltkonfigurationen. Keine DSHub-Tokens, Cookies, Browserprofile oder
persönlichen Manager-Einstellungen werden benötigt oder veröffentlicht.
