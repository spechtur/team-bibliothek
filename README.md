# Team-Bibliothek

Unsere gemeinsame Fachbibliothek im Büro: Was steht im Regal, wem gehört es, und wer hat es gerade mitgenommen?

## So funktioniert's

1. **Anmelden** mit dem Team-Passwort, dann den eigenen Namen wählen (das Gerät merkt ihn sich).
2. **Stöbern:** Suchen nach Titel, Autor:in, ISBN oder Notizen, filtern nach Thema oder Status.
3. **Mitnehmen:** Buch scannen oder antippen → «Ich nehme es mit». Beim Zurückstellen → «Ich bringe es zurück».
4. **Erfassen:** «Scannen» → Barcode (978…) ins Feld halten → Titel, Autor:in und Cover kommen automatisch → Besitzer:in und Themen wählen → speichern. Gleich das nächste Buch scannen.
5. **Notizen und Sterne** beim Buch hinterlassen, damit alle sehen, was wem gefallen hat.

## Wie das gebaut ist (zum Nachvollziehen)

| Teil | Was | Wo |
|---|---|---|
| Oberfläche | Eine einzige HTML-Datei mit CSS und JavaScript, ohne Framework | `index.html` |
| Datenbank | Supabase (Postgres) in der Region Zürich | Tabellen siehe `supabase/migrations/` |
| Zugriffsschutz | Ohne Team-Passwort liefert die Datenbank nichts (Row Level Security) | `supabase/migrations/002_nur_team_konto.sql` |
| Buchdaten | Deutsche Nationalbibliothek, ergänzend Google Books und Open Library | `lookupIsbn()` in `index.html` |
| Barcode | Android: eingebauter `BarcodeDetector`, iPhone: Bibliothek ZXing | `vendor/zxing.min.js` |
| Hosting | GitHub Pages: jeder Push auf `main` ist automatisch live | – |
| Wachhalter | GitHub Action pingt die Datenbank zweimal pro Woche, damit Supabase nicht pausiert | `.github/workflows/wachhalter.yml` |

In `config.js` stehen nur öffentliche Werte. Daten liegen nie im Repo.

Die Anforderungen stehen in [REQUIREMENTS.md](REQUIREMENTS.md), Hinweise für Claude Code in [CLAUDE.md](CLAUDE.md).
