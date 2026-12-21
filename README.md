# 🥙 Döner Clicker

Grill dir dein eigenes Dönerimperium – ein Idle-/Clicker-Spiel komplett auf Deutsch, inspiriert von Cookie Clicker, aber voll auf Döner spezialisiert.

**▶ Jetzt spielen:** https://anormal69.github.io/doener-clicker/

## Features

- **Next-Gen-Grafik mit WebGL-Shadern**: realistisch gemalter Döner mit Licht, Glanz und Relief, Lichtstrahlen, Glut-Funken, Dampf, Ayran mit Spiegelung, Bloom und Schockwelle beim Klicken, dazu ein drehender **3D-Dönerspieß** in der Bude
- **Grafikstufen** Automatisch, Hoch, Mittel und Leicht. Ohne Grafikkarte oder WebGL 2 läuft automatisch die leichte Grafik, und bei Ruckeln rechnet das Spiel die Auflösung selbst herunter
- **Großer, klickbarer Döner** (Maus, Touch oder Leertaste) mit Krümel-Partikeln und Döner-Regen
- **14 Gebäude** – vom Dönermesser über die Döner-Oma, Kalbsfarm und Gewürzmine bis zum Soßenportal, zur Döner-Zeitmaschine und zum Scharfprisma
- **Über 150 Upgrades**: Gebäude-Stufen, Oma-Synergien, Döner-Sorten (Knoblauchsoße, Dürüm, Iskender …), Klick-Handschuhe und Ayran-Upgrades
- **Goldene Döner** mit Dönerrausch (×7), Klickwahn (×777), Glückstreffern, Gratis-Gebäude, Preisnachlass (−50 %) und Döner-Regen zum Einsammeln
- **Über 70 Erfolge** – jeder füllt deinen Ayran-Stand
- **Dönerimperium neu gründen** (Prestige) mit Goldenen Gewürzen und dem **Gewürz-Baum**: dauerhafte Verbesserungen, die man mit Gewürzen kauft
- **Tagesbelohnung und Tagesaufgaben** mit Serie (Streak)
- **Drei Minispiele**: Dürüm wickeln, Soßen-Gedächtnis, Spieß drehen
- **Skins und Designs**: Dürüm, Steakdöner, Iskender, Gold sowie Bude-Designs (Bosporus, Nachtimbiss, Neon), freischaltbar durch Fortschritt
- **Bequemer Laden**: kaufen und verkaufen in ×1, ×10, ×100 oder **Max**, „Alle kaufen“ für Upgrades, Wartezeit bis zum nächsten Kauf im Tooltip
- **Statistik mit Verlaufsdiagramm** und dem Anteil jedes Gebäudes an der Produktion
- **Musik und Soundeffekte** (komplett generiert, keine Audiodateien) mit Lautstärkereglern
- **Als App installierbar** (PWA) und offline spielbar
- Deine eigene **Dönerbude** mit drehendem Spieß und allen Gebäuden
- **Konten und Rangliste**: Registrieren oder Anmelden beim Start, Spielstand in der Cloud (auf jedem Gerät weiterspielen), Gast-Modus ohne Konto, Rangliste nach Döner gesamt, Döner pro Sekunde und Goldenen Gewürzen, dazu **Gruppen für Freunde** mit Einladungscode
- Automatisches Speichern, Export/Import, Offline-Verdienst
- Läuft am PC, Tablet und Handy: drei Spalten am PC, Döner plus Laden oder Bude am Tablet, Tabs und Menü am Handy

## Konten und Rangliste einrichten (einmalig)

Eine reine GitHub-Seite hat keinen Server. Konten und Rangliste laufen deshalb über [Supabase](https://supabase.com) (kostenloser Plan reicht). Ohne diese Einrichtung läuft das Spiel normal als Gast.

1. Bei Supabase ein neues Projekt anlegen.
2. Im Dashboard **SQL Editor** öffnen, den Inhalt von [`supabase.sql`](supabase.sql) einfügen und auf **Run** klicken.
3. **Project Settings → API**: die **Project URL** und den **anon public** Key (neu: „publishable“ Key) kopieren und oben in `index.html` bei `SB_URL` und `SB_KEY` eintragen. Dieser Key darf öffentlich im Code stehen, die Zugriffsregeln aus Schritt 2 schützen die Daten. Erst dann lädt das Spiel die Supabase-Bibliothek, vorher bleibt es schlank.
4. **Authentication → Providers → Email**: „Confirm email“ ausschalten, wenn man sich ohne Bestätigungs-Mail anmelden können soll. Sonst bekommt jeder neue Spieler einen Bestätigungslink.
5. **Authentication → URL Configuration**: bei **Site URL** die Adresse der Webseite eintragen (für „Passwort vergessen“).

**Schutz der Rangliste:** Die Punkte meldet der Browser des Spielers. Ein Datenbank-Trigger in `supabase.sql` (`lb_guard`) begrenzt deshalb, wie schnell Werte steigen dürfen, und verhindert absurde Eingaben wie 1e300. Das ist nur ein grober Schutz. Jemand mit Programmierkenntnissen kann weiterhin langsam schummeln. Ein echter Schutz bräuchte eine Berechnung des Spiels auf dem Server.

**Gruppen:** Gruppen werden über Datenbank-Funktionen erstellt und betreten (`create_group`, `join_group` …). Dafür muss das aktuelle `supabase.sql` ausgeführt sein. Das Skript kann ohne Schaden mehrfach laufen, auch über eine bestehende Einrichtung.

## Updates veröffentlichen

Das Spiel prüft jede Minute die winzige Datei `version.txt` und zeigt bei einer neueren Version „Neues Update verfügbar. Bitte starte die Seite neu.“. Dafür müssen sich `APP_VERSION` in `index.html` und `version.txt` ändern. Das erledigt `./bump.sh` (fehlt `version.txt`, liest das Spiel die Version aus `index.html`). Wer Git-Hooks nutzen will: `git config core.hooksPath .githooks` bumpt die Version bei jedem Commit automatisch.

## Als App installieren

Auf der veröffentlichten Seite (https) kann man das Spiel installieren: am PC in Chrome/Edge über das Installieren-Symbol in der Adressleiste oder unter **Optionen**, am Handy über das Browser-Menü („Zum Startbildschirm“). Auf dem iPhone/iPad: Teilen-Symbol, dann „Zum Home-Bildschirm“. Der Service Worker (`sw.js`) holt `index.html` immer zuerst vom Netz, damit der Update-Hinweis weiter funktioniert, und hält den Rest offline bereit. Zur App gehören `manifest.webmanifest`, `sw.js` und die `icon-*.png`.

## Lokal starten

Einfach `index.html` im Browser öffnen – keine Installation nötig. (Service Worker und Installation funktionieren nur über http/https, nicht über `file://`.)

---
Ein Fanprojekt, nicht mit Cookie Clicker verbunden. Alle Grafiken sind selbst gezeichnet.
