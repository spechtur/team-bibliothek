# CLAUDE.md – Team-Bibliothek

> Projektgedächtnis für Claude Code
> Letzte Aktualisierung: 15.12.2026

---

## Projektüberblick

Web-App für die gemeinsame Fachbibliothek eines PH-Teams (ca. 10 Personen, 250–300 Bücher). Bücher per ISBN-Scan erfassen, stöbern, mitnehmen/zurückgeben, «gehört wem», Notizen und Bewertungen. Details: `REQUIREMENTS.md`.

Das Team soll beim Entstehen zuschauen können: Code einfach, gut kommentiert, kleine nachvollziehbare Commits mit deutschen Commit-Messages.

---

## Tech-Stack

- **Frontend:** Vanilla HTML/CSS/JS, kein Framework, kein Build-Schritt
- **Backend:** Supabase (Postgres + Auth), Region EU
- **Hosting:** GitHub Pages – Repo: github.com/spechtur/team-bibliothek (öffentlich)
- **Deployment:** Push auf `main` → automatisch live
- **ISBN-Lookup:** zuerst DNB (SRU-Schnittstelle, `oai_dc`), dann Google Books (ohne API-Key oft Fehler 429), dann Open Library – siehe `lookupIsbn()`. Cover: Open Library, sonst Google-Books-Vorschaubild
- **Barcode:** native `BarcodeDetector` wo vorhanden, sonst eine Scanner-Bibliothek (z.B. zxing-wasm), **lokal im Repo unter `vendor/`**, kein CDN
- **Supabase-Client:** `supabase-js` lokal unter `vendor/` oder direkte `fetch`-Aufrufe an die REST-API

---

## Datenmodell (Entwurf)

- `members` (id, name, active)
- `books` (id, isbn, title, authors, year, cover_url, owner_id → members, archived, created_at)
- `tags` (id, name) + `book_tags` (book_id, tag_id)
- `loans` (id, book_id, member_id, taken_at, returned_at) – offen = `returned_at is null`; Unique-Index: max. eine offene Ausleihe pro Buch
- `notes` (id, book_id, member_id, text, created_at)
- `ratings` (book_id, member_id, stars 1–5) – PK (book_id, member_id)

---

## Sicherheit

- Ein gemeinsames Supabase-Auth-Konto fürs Team (E-Mail + Passwort). Login-Maske fragt nur das Team-Passwort ab.
- **RLS auf allen Tabellen aktiv**, Policies nur für `authenticated`. Rolle `anon` darf nichts.
- Im Frontend steht nur der Publishable/Anon-Key, niemals der Service-Role-Key.
- Gewählter Name wird in `localStorage` gespeichert (Vertrauensbasis, kein echter Identitätsnachweis).

---

## Design-System

PH-Bold (siehe Skill `ph-bold`): ganzflächige PH-Farben, fette Sans-Versalien, Serif-Kursive für Erklärsätze, abgerundete Nummernkästchen und Buttons, Mobile-first.

- Ausnahme zur PH-Bold-Regel «keine externen Ressourcen»: Buchcover von Open Library/Google Books und API-Aufrufe sind nötig. Bibliotheken trotzdem lokal einbinden.

---

## Konventionen

- Alle Texte Deutsch (de-CH, «ss» statt «ß»), Du-Form, Gendern mit Doppelpunkt
- Mobile-first, grosse Touch-Ziele (Scan am Regal)
- Fehler immer sichtbar machen, nie still schlucken
- SQL-Migrationen als Dateien unter `supabase/migrations/` ablegen, damit das Team sie lesen kann

---

## Bekannte Einschränkungen

- iOS Safari hat keine `BarcodeDetector`-API → Fallback-Bibliothek zwingend
- Kamera nur über HTTPS (GitHub Pages ok, lokal `localhost`)
- Supabase-Gratisplan pausiert nach 7 Tagen Inaktivität → GitHub Action als wöchentlicher Wachhalter
- Open Library kennt kaum deutschsprachige Fachbücher, Google Books ohne API-Key ist oft überlastet → DNB als Hauptquelle, manuelle Erfassung als Notnagel

---

## Verwandte Tools im Repo

- Davids andere spechtur-Tools (z.B. gespraechskarten, partnerinterview) als Referenz für Struktur und PH-Bold-Umsetzung
