# Informationele Documentatie - IT Support Stack

Dit document legt uit hoe de omgeving is opgebouwd, waarom voor deze tools is gekozen en welke best practices en beveiligingsmaatregelen zijn toegepast.

## 1. Architectuur en componenten

De oplossing bestaat uit 5 containers die samenwerken via Docker Compose:

1. **MariaDB (`mariadb:11.7.2`) - Aparte database-container**
   - Beide applicaties die een relationele database nodig hebben (GLPI en BookStack) gebruiken deze ene centrale database-container, maar elk in een volledig gescheiden database (`glpi` en `bookstack`) met een eigen gebruiker.
   - Bij de eerste opstart draait `/docker-entrypoint-initdb.d/01-init.sh` automatisch. Dit script maakt de databases en gebruikers aan op basis van omgevingsvariabelen uit `.env`.

2. **GLPI (`glpi/glpi:11.0.14`) - Ticketing systeem**
   - Bekende open-source IT service desk voor het aanmaken, toewijzen en opvolgen van supporttickets.
   - Werkt rechtstreeks met MariaDB zonder zware extra afhankelijkheden.

3. **BookStack (`lscr.io/linuxserver/bookstack:version-v26.12`) - Wiki / Knowledge Base**
   - Eenvoudige wiki om handleidingen, artikels en bestanden (PDF's, afbeeldingen, configs) te delen binnen het IT-team.
   - Verbindt bij opstart direct via omgevingsvariabelen met MariaDB en voert zelf de database-migraties uit.

4. **Uptime Kuma (`louislam/uptime-kuma:1.23.16`) - Statuspagina en monitoring**
   - Controleert continu of GLPI, BookStack, MariaDB en eventuele extra (fictieve) services online zijn.
   - Biedt een publieke statuspagina voor gebruikers en stuurt automatisch meldingen wanneer een service uitvalt of terug online komt.

5. **Mailpit (`axllent/mailpit:v1.21`) - Lokale SMTP-server voor alerting**
   - Vangt uitgaande e-mailmeldingen van Uptime Kuma (en BookStack) op via intern SMTP (`mailpit:1025`) en toont ze live in een web-inbox op poort `8025`.
   - Groot voordeel voor portabiliteit: alerts werken direct op elke Docker host zonder dat er externe Gmail/Office365-wachtwoorden of internet-SMTP nodig zijn.

## 2. Netwerksegmentatie

In `docker-compose.yml` zijn twee gescheiden bridge-netwerken gedefinieerd:

- **`frontend`:** Voor verkeer tussen de host/browser en de webapplicaties (GLPI, BookStack, Uptime Kuma, Mailpit).
- **`backend` (`internal: true`):** Intern netwerk zonder directe toegang naar buiten. MariaDB hangt enkel aan dit netwerk en heeft geen gepubliceerde host-poort (`ports` ontbreekt bewust). Enkel containers op `backend` kunnen verbinding maken met `db:3306`.

## 3. Persistente opslag (Volumes)

Alle data blijft bewaard bij het herstarten of opnieuw aanmaken van containers via Docker **named volumes**:

- `mariadb_data` -> `/var/lib/mysql` (alle databases van GLPI en BookStack)
- `bookstack_data` -> `/config` (BookStack configuratie en geuploade bestanden)
- `glpi_data` -> `/var/glpi` (GLPI configuratie, bijlagen en plugins)
- `uptime_kuma_data` -> `/app/data` (monitors, statuspagina en alert-instellingen)

Het initialisatiescript `./db/init` wordt **read-only** (`:ro`) gemount in de database-container.

## 4. Security en best practices

- **Version pinning:** Geen enkele container gebruikt `:latest`. Elke image staat vast op een specifieke versie om onverwachte wijzigingen te vermijden.
- **Geen cleartext secrets in Git of Compose:** Alle wachtwoorden worden ingelezen via `.env` (met verplichte validatie via `${VAR:?required}`). Het `.env`-bestand staat in `.gitignore`; enkel `.env.example` met placeholders zit in de repository.
- **Least privilege op database-niveau:** `bookstack_user` heeft enkel rechten op de database `bookstack`, en `glpi_user` enkel op de database `glpi` (plus `SELECT` op `mysql.time_zone_name` voor tijdzones). Geen enkele applicatie gebruikt het `root`-account.
- **Opstartvolgorde en stabiliteit:** `db` heeft een `healthcheck` (`healthcheck.sh --connect --innodb_initialized`). BookStack en GLPI wachten via `depends_on` (`condition: service_healthy`) tot de database volledig klaar is. Alle containers gebruiken `restart: unless-stopped`.
