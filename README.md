# 🥙 Döner Clicker

Grill dir dein eigenes Dönerimperium – ein Idle-/Clicker-Spiel komplett auf Deutsch, inspiriert von Cookie Clicker, aber voll auf Döner spezialisiert.

**▶ Jetzt spielen:** https://anormal69.github.io/doener-clicker/

## Features

- **Großer, klickbarer Döner** (Maus, Touch oder Leertaste) und Autoclicker (Taste W oder Knopf, 10 Klicks pro Sekunde) mit eigener Vektorgrafik, Krümel-Partikeln und Döner-Regen
- **14 Gebäude** – vom Dönermesser über die Döner-Oma, Kalbsfarm und Gewürzmine bis zum Soßenportal, zur Döner-Zeitmaschine und zum Scharfprisma
- **Über 150 Upgrades**: Gebäude-Stufen, Oma-Synergien, Döner-Sorten (Knoblauchsoße, Dürüm, Iskender …), Klick-Handschuhe und Ayran-Upgrades
- **Goldene Döner** mit Dönerrausch (×7), Klickwahn (×777) und Glückstreffern
- **Über 70 Erfolge** – jeder füllt deinen Ayran-Stand
- **Dönerimperium neu gründen** (Prestige) mit Goldenen Gewürzen
- Deine eigene **Dönerbude** mit drehendem Spieß und allen Gebäuden
- **Konten und Rangliste**: Registrieren oder Anmelden beim Start, Spielstand in der Cloud (auf jedem Gerät weiterspielen), Gast-Modus ohne Konto, Rangliste nach Döner gesamt, Döner pro Sekunde und Goldenen Gewürzen
- Automatisches Speichern, Export/Import, Offline-Verdienst
- Läuft am PC, Tablet und Handy

## Konten und Rangliste einrichten (einmalig)

Eine reine GitHub-Seite hat keinen Server. Konten und Rangliste laufen deshalb über [Supabase](https://supabase.com) (kostenloser Plan reicht). Ohne diese Einrichtung läuft das Spiel normal als Gast.

1. Bei Supabase ein neues Projekt anlegen.
2. Im Dashboard **SQL Editor** öffnen, den Inhalt von [`supabase.sql`](supabase.sql) einfügen und auf **Run** klicken.
3. **Project Settings → API**: die **Project URL** und den **anon public** Key (neu: „publishable“ Key) kopieren und oben in `index.html` bei `SB_URL` und `SB_KEY` eintragen. Dieser Key darf öffentlich im Code stehen, die Zugriffsregeln aus Schritt 2 schützen die Daten.
4. **Authentication → Providers → Email**: „Confirm email“ ausschalten, wenn man sich ohne Bestätigungs-Mail anmelden können soll. Sonst bekommt jeder neue Spieler einen Bestätigungslink.
5. **Authentication → URL Configuration**: bei **Site URL** die Adresse der Webseite eintragen (für „Passwort vergessen“).

Hinweis: Die Punkte der Rangliste meldet der Browser des Spielers. Jemand mit Programmierkenntnissen kann sie also fälschen.

## Updates veröffentlichen

Das Spiel prüft jede Minute, ob auf dem Server eine neuere Version liegt, und zeigt dann „Neues Update verfügbar. Bitte starte die Seite neu.“. Dafür muss sich die Zahl `APP_VERSION` in `index.html` ändern. Das erledigt `./bump.sh`. Wer Git-Hooks nutzen will: `git config core.hooksPath .githooks` bumpt die Version bei jedem Commit automatisch.

## Lokal starten

Einfach `index.html` im Browser öffnen – keine Installation nötig.

---
Ein Fanprojekt, nicht mit Cookie Clicker verbunden. Alle Grafiken sind selbst gezeichnet.
