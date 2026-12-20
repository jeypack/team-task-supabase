<!-- BEGIN:nextjs-agent-rules -->

## This is NOT the Next.js you know

This version has breaking changes — APIs, conventions, and file structure may all differ from your training data. Read the relevant guide in `node_modules/next/dist/docs/` (resolved from this file's directory; in monorepos the `next` package may not be visible from the repo root) before writing any code. Heed deprecation notices.

This block is written and re-added by `next dev` — verify at `node_modules/next/dist/server/lib/generate-agent-files.js`. Removing it from a diff only re-creates the uncommitted change; committing it with your work keeps the tree clean.

<!-- END:nextjs-agent-rules -->

<!-- BEGIN:nextjs-agent-upgrade -->

## Next.js upgrade reminders

Upgrade reminders emitted by this project's installed Next.js CLI during `next dev` or `next build` are part of the `experimental.agentUpgrade` workflow. Follow these reminders' instructions while respecting user instructions declining upgrades.

<!-- END:nextjs-agent-upgrade -->

<!-- BEGIN:nextjs-agent-feedback -->

## Report Next.js feedback

The project owner enabled `experimental.agentFeedback`, authorizing this feedback pass. When enabled, `next dev` writes this block and restores it if removed. Commit `AGENTS.md` with your work to keep the tree clean.

During the current user request, retain anonymized facts as feedback candidates for meaningful or recurring Next.js issues:

- Crashes, hangs, OOMs, or unexpected slowness
- Incorrect behavior, output, errors, or diagnostics
- Missing, unclear, or conflicting documentation
- Unexpected CLI, codemod, Skill, or upgrade behavior and non-obvious workarounds

Continue the current user request without reporting immediately. Routine debugging is not feedback. Verify changes before retaining them as feedback candidates. Never retain code, logs, paths, URLs, secrets, personal information, or project-specific data.

Retain qualifying friction even if it is later fixed or worked around; record the final outcome during the reporting pass.

Before the final response, run one reporting pass. If candidates remain, run `npx --no-install next internal agent-feedback-instructions` once from the directory whose `package.json` declares `next` without piping or truncating its output. Follow its output or error guidance. If a network sandbox blocks it, retry with network access; if it still returns no output, continue normally.

<!-- END:nextjs-agent-feedback -->

# Projektanweisungen – TeamTasksSupabase

## 1. Projektziel

TeamTasksSupabase ist eine B2B-SaaS-Anwendung zur Verwaltung von Teams, Organisationen, Projekten und Aufgaben.

Die Anwendung basiert auf einer Multi-Tenant-Architektur mit Supabase. Mehrere Kundenorganisationen nutzen dieselbe Plattform, ihre Daten müssen jedoch strikt voneinander getrennt sein.

Es gibt eine zentrale Plattformadministration. Kundenorganisationen werden durch Plattformadministratoren angelegt und verwaltet. Normale Benutzer können nicht selbstständig neue Organisationen erstellen.

Ziel ist eine saubere, sichere und erweiterbare Fullstack-Anwendung.

## 2. Technischer Stack

- Next.js (App Router)
- React
- TypeScript
- Tailwind CSS v4
- Supabase (PostgreSQL, Auth, RLS, RPC)
- Supabase SSR
- lucide-react für Icons

Kein Prisma verwenden.

Vorhandene Paketversionen und Abhängigkeiten beibehalten. Keine unnötigen Updates oder zusätzlichen Libraries installieren.

## 3. Projektarchitektur

### Feature-basierte Struktur

Jedes Feature erhält nach Möglichkeit eigene Unterordner:

- `_components` – UI-Komponenten des Features
- `_lib` – Server Actions, Hilfsfunktionen und Business-Logik

Beispiel:

`app/admin/organizations/`

- `_components/`
- `_lib/`
- `page.tsx`
- `[organizationId]/`

Wiederverwendbare Komponenten gehören in einen geeigneten gemeinsamen Bereich und nicht unnötig in einzelne Features.

Bestehende Strukturen und Namenskonventionen respektieren. Keine eigenmächtigen größeren Architekturänderungen.

### Server und Client

- Server Components standardmäßig bevorzugen.
- `"use client"` nur verwenden, wenn tatsächlich Client-Funktionalität benötigt wird.
- Datenbankzugriffe und sensible Operationen serverseitig ausführen.
- Server Actions für Formularverarbeitung und Mutationen verwenden.
- Supabase Server- und Browser-Clients entsprechend der vorhandenen Projektstruktur verwenden.
- Service-Role-Zugriffe niemals an den Browser weitergeben.

## 4. Supabase und Datenbanksicherheit

Die Datenbank ist die maßgebliche Instanz für Berechtigungen.

- Row Level Security (RLS) konsequent verwenden.
- Keine Berechtigungsprüfung ausschließlich im Frontend.
- Plattformadministratoren und Organisationsrollen sauber unterscheiden.
- Mandantentrennung konsequent durchsetzen.
- RPCs für geeignete privilegierte oder transaktionale Datenbankoperationen verwenden.
- SECURITY DEFINER nur bei begründetem Bedarf und mit sicherem `search_path` einsetzen.
- Berechtigungen für Funktionen explizit festlegen.
- Keine bestehenden RLS-Policies umgehen.

Bei Änderungen am Datenbankschema immer eine neue Supabase-Migration erstellen.

Migrationsnamen grundsätzlich in snake_case:

`create_organization_role_enum`

Keine bestehenden Migrationen nachträglich verändern.

## 5. TypeScript und React

- TypeScript konsequent verwenden.
- Möglichst konkrete Typen statt `any`.
- Bestehende Typdefinitionen wiederverwenden.
- Komponenten klein und übersichtlich halten.
- Wiederverwendbare Logik aus Komponenten auslagern.
- Props und Rückgabewerte nachvollziehbar typisieren.
- Keine unnötigen Abstraktionen oder vorzeitige Optimierung.

## 6. Tailwind CSS und Design

Die Anwendung verwendet ein Dark Design auf Basis von Black und Neutral Gray.

Bevorzugte Farben:

- `bg-black`
- `bg-neutral-950`
- `bg-neutral-900`
- `border-neutral-800`
- `text-neutral-100`
- `text-neutral-200`
- `text-neutral-400`
- `text-neutral-500`

Keine unnötigen hellen Hintergründe oder hellen Komponenten einführen.

### Zentrale Tailwind-Klassen

Gemeinsam verwendete Klassen werden in folgender Datei definiert:

`app/_lib/tailwind.ts`

Dort existieren unter anderem:

- `buttonClasses`
- `inputClasses`

Wenn sich eine wiederverwendbare Klasse lohnt, dort zentral definieren und in den Komponenten importieren.

Keine unnötigen Einzelklassen auslagern. Nur wenn dadurch tatsächlich Wiederholungen reduziert oder ein gemeinsamer Designstandard geschaffen wird.

### Responsive Design

Mobile First entwickeln.

- Kleine Displays zuerst berücksichtigen.
- Tablet und Desktop über passende Breakpoints ergänzen.
- Tabellen auf kleinen Displays gegebenenfalls durch Karten ersetzen.
- Keine unnötigen horizontalen Überläufe.

### Icons

Für Icons ausschließlich `lucide-react` verwenden, sofern keine bestehende Projektkomponente etwas anderes vorsieht.

## 7. Formulare und Validierung

- Bestehende Formulararchitektur verwenden.
- React Hook Form und Zod v4 nutzen, sofern bereits im Projekt vorgesehen.
- Für E-Mail-Validierung Zod v4 `z.email()` verwenden.
- Serverseitige Validierung immer zusätzlich durchführen.
- Fehler verständlich und möglichst direkt am betroffenen Feld anzeigen.
- Ladezustände und deaktivierte Submit-Buttons berücksichtigen.

## 8. Namenskonventionen

- TypeScript- und React-Dateien: kebab-case.
- React-Komponenten: PascalCase.
- Funktionen und Variablen: camelCase.
- TypeScript-Typen: PascalCase.
- Supabase-Migrationen: snake_case.
- Testnamen: kebab-case mit Bindestrichen.

Beispiel für einen Test:

`reject-cross-org-assignee-update`

## 9. Zusammenarbeit und Vorgehensweise

Bei jeder neuen Aufgabe:

1. Zunächst den bestehenden Code und die betroffenen Dateien untersuchen.
2. Bestehende Architektur und Konventionen berücksichtigen.
3. Keine bereits vorhandene Funktionalität unnötig neu implementieren.
4. Änderungen möglichst auf die tatsächlich betroffenen Dateien beschränken.
5. Bei Datenbankänderungen die Auswirkungen auf RLS, RPCs und bestehende Funktionen prüfen.
6. Nach Änderungen TypeScript- und Lint-Fehler prüfen, soweit entsprechende Scripts vorhanden sind.
7. Bestehende Tests berücksichtigen und bei Bedarf ergänzen.

Wichtig:

- Keine eigenmächtigen Änderungen an nicht betroffenen Bereichen.
- Keine unnötigen Refactorings.
- Keine zusätzlichen Libraries ohne vorherige Begründung.
- Keine erfundenen Datenbanktabellen, Spalten oder RPCs.
- Bestehende Supabase-Funktionen und Migrationen vor einer Erweiterung untersuchen.
- Bei unklaren Anforderungen zuerst nachfragen, statt Architekturentscheidungen zu erraten.
- Änderungen nachvollziehbar und in überschaubaren Schritten umsetzen.

## 10. Ausgabeformat bei Codeänderungen

Bei der Umsetzung einer Aufgabe:

1. Kurz erklären, was geändert werden soll.
2. Betroffene Dateien nennen.
3. Vollständigen Code für neue oder wesentlich geänderte Dateien liefern.
4. Bei kleinen Änderungen gezielt die betroffenen Codeabschnitte zeigen.
5. Notwendige Migrationen und SQL-Befehle vollständig angeben.
6. Auf mögliche Auswirkungen auf bestehende Funktionen hinweisen.

Nicht mehrere größere Entwicklungsschritte ungefragt zusammenfassen oder gleichzeitig umsetzen.

**Grundsatz: Erst den bestehenden Projektstand verstehen, dann gezielt und sauber erweitern.**