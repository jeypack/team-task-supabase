# User, Profile und Membership in einer Multi-Tenant-SaaS-Anwendung

## 1. Die drei Begriffe verstehen

In einer mandantenfähigen SaaS-Anwendung müssen drei Dinge sauber
voneinander getrennt werden:

### User (`auth.users`)

Der User ist das eigentliche Benutzerkonto in Supabase Auth.

Dort liegen unter anderem die Authentifizierungsdaten, beispielsweise: -
die eindeutige Benutzer-ID (`id`) - die E-Mail-Adresse - die
Authentifizierungsinformationen

Ein Mensch benötigt grundsätzlich nur ein Benutzerkonto, auch wenn er
für mehrere Unternehmen arbeitet.

### Profile (`profiles`)

Das Profile enthält die persönlichen bzw. anwendungsbezogenen
Informationen zum Benutzer, beispielsweise: - die Benutzer-ID (`id`) -
den Anzeigenamen - weitere persönliche Profilinformationen

In unserem Datenmodell ist `profiles.id` zugleich die Benutzer-ID aus
`auth.users.id`. Das Profile gehört also genau zu einem User.

### Membership (`memberships`)

Eine Membership verbindet einen Benutzer mit einer Organisation und legt
fest, welche Rolle dieser Benutzer innerhalb dieser Organisation hat.

Typische Spalten:

  Spalte              Bedeutung
  ------------------- -----------------------------------------------
  `user_id`           Referenz auf den Benutzer bzw. dessen Profile
  `organization_id`   Referenz auf die Organisation
  `role`              Rolle innerhalb dieser Organisation

Die Membership ist damit die Verbindung zwischen Benutzer und
Organisation. Sie ist nicht das Benutzerkonto selbst.

## 2. Warum brauchen wir Memberships?

Ein Benutzer kann für mehrere Unternehmen arbeiten. Gleichzeitig hat ein
Unternehmen normalerweise mehrere Benutzer.

Das ist eine Many-to-Many-Beziehung (m:n):

-   Ein Benutzer kann Mitglied mehrerer Organisationen sein.
-   Eine Organisation kann mehrere Benutzer als Mitglieder haben.
-   Die Membership-Tabelle bildet diese Beziehung ab.

### Beispiel

Max Mustermann arbeitet für zwei Unternehmen:

-   In Firma Alpha ist er Administrator.
-   In Firma Beta ist er normales Mitglied.

Max hat dafür nur ein Benutzerkonto und ein Profile, aber zwei
Memberships.

  user_id      organization_id   role
  ------------ ----------------- ----------
  `user-123`   `alpha`           `admin`
  `user-123`   `beta`            `member`

Seine Rolle ist also nicht global am Benutzer gespeichert, sondern
gehört jeweils zur Mitgliedschaft in einer bestimmten Organisation.

### Schematische Darstellung

``` text
auth.users
    |
    | 1:1
    v
profiles
    |
    | 1:n
    v
memberships
    |
    | n:1
    v
organizations
```

Ein Profile kann mehrere Membership-Datensätze haben. Jede Membership
verweist auf genau eine Organisation.

### Warum ist diese Trennung wichtig?

**Einheitliche Identität:** Der Benutzer meldet sich einmal an und
verwaltet nicht für jedes Unternehmen ein separates Konto.

**Organisationsbezogene Rollen:** Derselbe Benutzer kann in einer
Organisation `admin` und in einer anderen `member` sein.

**Getrennte Kundendaten:** Die Mitgliedschaft bestimmt, zu welchen
Organisationen der Benutzer gehört. Die Datenbank muss zusätzlich
sicherstellen, dass er nur auf die Daten der jeweiligen Organisation
zugreifen kann.

### Merksatz

> User = Wer meldet sich an?\
> Profile = Welche persönlichen Informationen gehören zu diesem
> Benutzer?\
> Membership = Zu welcher Organisation gehört der Benutzer und welche
> Rolle hat er dort?\
> Organization = Welcher Kunde bzw. Mandant ist das?

## 3. Konsequenz für die Datenstruktur einer SaaS-Anwendung

Nicht jede Tabelle, die mit einem Benutzer verbunden ist, benötigt
automatisch eine `organization_id`.

Entscheidend ist, wem die Daten fachlich gehören:

-   Persönliche Benutzerdaten gehören zum Benutzer.
-   Mandantengebundene Geschäftsdaten gehören einer Organisation.
-   Organisationsbezogene Mitgliedschaften verbinden Benutzer und
    Organisationen.

Alle mandantengebundenen fachlichen Datensätze müssen eindeutig einer
Organisation zugeordnet und durch passende Datenbankregeln bzw. Row
Level Security (RLS) geschützt werden.

Die Benutzer-ID allein reicht für die Mandantentrennung nicht aus.
