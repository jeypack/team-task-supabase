This is a [Next.js](https://nextjs.org) project bootstrapped with [`create-next-app`](https://nextjs.org/docs/app/api-reference/cli/create-next-app).

## Getting Started

First, run the development server:

```bash
npm run dev
# or
yarn dev
# or
pnpm dev
# or
bun dev
```

Open [http://localhost:3000](http://localhost:3000) with your browser to see the result.

You can start editing the page by modifying `app/page.tsx`. The page auto-updates as you edit the file.

This project uses [`next/font`](https://nextjs.org/docs/app/building-your-application/optimizing/fonts) to automatically optimize and load [Geist](https://vercel.com/font), a new font family for Vercel.

## Learn More

To learn more about Next.js, take a look at the following resources:

- [Next.js Documentation](https://nextjs.org/docs) - learn about Next.js features and API.
- [Learn Next.js](https://nextjs.org/learn) - an interactive Next.js tutorial.

You can check out [the Next.js GitHub repository](https://github.com/vercel/next.js) - your feedback and contributions are welcome!

## Deploy on Vercel

The easiest way to deploy your Next.js app is to use the [Vercel Platform](https://vercel.com/new?utm_medium=default-template&filter=next.js&utm_source=create-next-app&utm_campaign=create-next-app-readme) from the creators of Next.js.

Check out our [Next.js deployment documentation](https://nextjs.org/docs/app/building-your-application/deploying) for more details.


###

1. Lokal entwickeln
   
   SQL-Migrationen unter supabase/migrations/ erstellen.
2. Lokal anwenden und testen
   supabase db reset
   
   
   Spielt alle Migrationen erneut ein und setzt die lokale Datenbank auf diesen Stand zurück.
3. TypeScript-Typen generieren
   supabase gen types typescript --schema public > types/database.types.ts
4. Online-Projekt verbinden
   supabase login
   supabase link --project-ref DEINE_PROJECT_REF
5. Migrationen online übertragen
   
   Erst prüfen:
   supabase db push --dry-run --remote
   
   
   Dann übertragen:
   supabase db push --remote

Wichtig: db reset verwenden wir hier nur lokal. Es löscht die lokale Datenbank und baut sie aus den Migrationen neu auf. Niemals versehentlich db reset --remote ausführen – das würde die entfernte Datenbank zurücksetzen.

alpha@test.local - Tester1234
beta@test.local  - Getestet123
delta@test.local - UndSoEins567
gamma@test.local - dasNunWieda76

| id                                   | email            | email_confirmed_at            | display_name | created_at                    |
| ------------------------------------ | ---------------- | ----------------------------- | ------------ | ----------------------------- |
| 67df98a2-4d37-4a78-82b4-cd9eddc68948 | alpha@test.local | 2026-12-10 18:11:08.310869+00 | null         | 2026-12-10 18:11:08.30708+00  |
| a5df4b14-8868-472a-a6ed-043d42a353c8 | beta@test.local  | 2026-12-10 18:11:35.566311+00 | null         | 2026-12-10 18:11:35.562735+00 |
| 3f882dd3-ea06-4c06-93c0-7f40907819b9 | delta@test.local | 2026-12-10 18:50:20.826448+00 | null         | 2026-12-10 18:50:20.809768+00 |
| 9bd0e5b6-aa5e-4f75-886d-9e708d2e6790 | gamma@test.local | 2026-12-10 22:46:48.309817+00 | null         | 2026-12-10 22:46:48.2734+00   |

### Unser bisheriger Zwischenstand:
Tabelle / Funktion	Test	Ergebnis
organizations	Eigene Organisationen sehen	OK
memberships	Eigene Mitgliedschaften sehen	OK
create_organization()	Organisation + Owner anlegen	OK
projects	Projekte in eigener Organisation erstellen	OK
projects	Nur eigene Organisationsprojekte sehen	OK

### Testübersicht: Membership-Verwaltung
*Alle 14 Tests sind erfolgreich durchgelaufen (einschließlich der Vorbereitung für Test 12).*

| Nr. |	Test | Ergebnis |
| ----|------|----------|
| 1	| allow-owner-add-member | PASS |
| 2	| allow-owner-add-admin	| PASS |
| 3	| allow-admin-add-member | PASS |
| 4	| reject-admin-add-admin | PASS |
| 5	| reject-member-add-member | PASS |
| 6	| reject-cross-org-add-member	| PASS |
| 7	| reject-duplicate-membership	| PASS |
| 8	| allow-owner-update-member-role	| PASS |
| 9	| reject-admin-update-member-role	| PASS |
| 10	| reject-owner-role-change	| PASS |
| 11	| allow-admin-remove-member	| PASS |
| 12	| reject-admin-remove-admin	| PASS |
| 13	| allow-owner-remove-admin	| PASS |
| 14	| reject-owner-removal	| PASS |

### Vollständiger Schema-Dump über das Terminal
supabase db dump --local --schema public -f supabase/live-schema.sql

### Ungenützte Images löschen
docker image prune -a

### Zeigt alle Container, auch gestoppte.
docker ps -a

### Zeigt den Speicherverbrauch.
docker system df

