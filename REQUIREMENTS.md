# REQUIREMENTS – Team-Bibliothek

> Erstellt: 15.12.2026
> Autor: David Halser / PHGR
> Status: Draft

---

## 1. Projektzweck

Eine schlanke Web-App für die gemeinsame Fachbibliothek unseres PH-Teams (ca. 250–300 Bücher aus Pädagogik, Psychologie, Bildung und Didaktik). Sie zeigt, was wir haben, wem es gehört und wer gerade was aus dem Regal mitgenommen hat. Erfasst wird per ISBN-Scan mit dem Handy, damit es keine stundenlange Tipperei braucht.

Nebenziel: Das Team soll nachvollziehen können, wie so ein Tool entsteht. Code und Dokumentation bleiben deshalb bewusst einfach und lesbar.

---

## 2. Nutzer & Kontext

- **Primäre Nutzer:** ca. 10 Dozierende des Teams
- **Nutzungskontext:** am Regal im Büro (erfassen, mitnehmen, zurückbringen) und von zuhause (stöbern: «Gibt es etwas zu Thema X?»)
- **Gerät:** Mobile-first (Scan am Regal), Desktop ebenso nutzbar

---

## 3. Funktionale Anforderungen

### Pflicht

| # | Feature | Akzeptanzkriterium |
|---|---------|-------------------|
| F1 | **Team-Login + Namenswahl** | Ohne Team-Passwort sind keine Daten sichtbar. Nach dem Login wählt man seinen Namen aus einer Liste; die Wahl wird auf dem Gerät gemerkt. |
| F2 | **Erfassen per ISBN-Scan** | Barcode mit der Handykamera scannen → Titel, Autor:in, Jahr und Cover werden automatisch ausgefüllt (DNB, ergänzend Google Books und Open Library). Man ergänzt nur noch «gehört» und optional Themen. Funktioniert auf iPhone (Safari) und Android (Chrome). |
| F3 | **Manuelle Erfassung** | Wird keine ISBN gefunden oder hat das Buch keinen Barcode, kann man Titel/Autor:in von Hand eintragen. |
| F4 | **Gehört wem** | Jedes Exemplar hat eine Besitzerin / einen Besitzer aus der Teamliste. |
| F5 | **Stöbern & Suchen** | Volltextsuche über Titel, Autor:in, Notizen; Filter nach Thema/Tag und Status («im Regal» / «ausgeliehen»). Ergebnis erscheint ohne Seitenneuladen. |
| F6 | **Mitnehmen / Zurückgeben** | Buch scannen oder in der Liste antippen → «Ich nehme es mit» setzt meinen Namen und das Datum. «Zurückgegeben» löst das wieder. Status ist sofort für alle sichtbar. |
| F7 | **Ausleihdauer sichtbar** | Ausgeliehene Bücher zeigen «bei Anna seit 47 Tagen». Keine Fristen, keine Mahnungen. |
| F8 | **Themen/Tags selbst verwalten** | Tags können in der App angelegt, umbenannt und gelöscht werden; ein Buch kann mehrere Tags haben. Die Regal-Systematik wird später festgelegt und darf sich ändern. |
| F9 | **Teamliste verwalten** | Namen können in der App hinzugefügt und deaktiviert werden (z.B. bei Weggang). |

### Nice to have (Version 1, wenn Aufwand vertretbar)

| # | Feature | Akzeptanzkriterium |
|---|---------|-------------------|
| N1 | **Notizen** | Pro Buch können Teammitglieder kurze Notizen hinterlassen («gut für Modul X»), mit Name und Datum. |
| N2 | **Bewertungen** | Pro Buch und Person 1–5 Sterne; angezeigt werden Durchschnitt und wer wie bewertet hat. |

---

## 4. Nicht im Scope

- Leihfristen, Mahnungen, Erinnerungs-Mails
- Vormerkungen / Reservationen
- Individuelle Passwörter pro Person
- Anbindung an die Hochschulbibliothek (swisscovery)
- Native App (es bleibt eine Web-App, optional «Zum Home-Bildschirm hinzufügen»)

---

## 5. Fehlerfälle & Edge Cases

| Fehlerfall | Erwartetes Verhalten |
|------------|---------------------|
| ISBN nicht gefunden | Meldung «Nicht gefunden – trag es von Hand ein» und vorausgefülltes Formular mit der ISBN |
| Kamera verweigert / kein Scanner | ISBN kann von Hand eingetippt werden |
| Buch doppelt vorhanden | Erlaubt: jedes Exemplar ist ein eigener Eintrag mit eigener Besitzerin. Beim Erfassen Hinweis «Gibt es schon 1×» |
| Jemand vergisst die Rückgabe | Keine Mahnung; Dauer sichtbar (F7) |
| Buch verschwindet oder geht zurück an Besitzer:in | Archivieren statt löschen; Notizen und Bewertungen bleiben erhalten |
| Netzwerkfehler | Verständliche Fehlermeldung, Aktion kann wiederholt werden; keine stillen Fehler |
| Zwei Personen nehmen gleichzeitig dasselbe Buch | Die zweite Aktion wird abgelehnt mit «Ist gerade bei X» |
| Falscher Name gewählt | Name jederzeit oben wechselbar |
| Leere Pflichtfelder | Titel ist Pflicht; Validierungsmeldung |
| Supabase-Projekt pausiert (Gratis-Plan nach 7 Tagen Inaktivität) | Automatischer «Wachhalter» (GitHub Action, wöchentliche Abfrage) |

---

## 6. Technische Rahmenbedingungen

- **Hosting:** GitHub Pages (spechtur), öffentliches Repo – im Repo liegen keine Daten
- **Backend:** Supabase, Region EU (Zürich falls verfügbar, sonst Frankfurt)
- **Zugriffsschutz:** Ein gemeinsames Supabase-Auth-Konto für das Team; Row Level Security erlaubt Lesen/Schreiben nur für angemeldete Zugriffe
- **ISBN-Daten:** Deutsche Nationalbibliothek (DNB), ergänzend Google Books und Open Library
- **Barcode-Scan:** muss auf iOS Safari laufen (dort fehlt die native BarcodeDetector-API) → Scanner-Bibliothek lokal im Repo
- **Design:** PH-Bold (Davids Skill)
- **Datenschutz:** Nur Vornamen bzw. Kürzel, keine E-Mails, keine sensiblen Daten. Ausleih-Infos, Notizen und Bewertungen sind für das ganze Team sichtbar. Weil alle dasselbe Login teilen, beruht die Namenswahl auf Vertrauen.

---

## 7. Offene Fragen

- [ ] Regal-Systematik / Tags – wird später in der App festgelegt
- [ ] Wer verwaltet das Team-Passwort und das Supabase-Konto?
- [ ] Repo-Name (Vorschlag: `spechtur/team-bibliothek`)
- [ ] Sollen Notizen/Bewertungen schon in Version 1 kommen oder in einem zweiten Schritt?
