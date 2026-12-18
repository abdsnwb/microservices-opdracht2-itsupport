# Procedurale Documentatie - IT Support Stack

Dit document bevat de stap-voor-stap procedures voor het opstarten, inrichten, testen, backuppen en troubleshooten van de omgeving.

## 1. Installatie op een nieuwe Docker host

1. Kopieer de projectmap (of clone de Git repository) naar de Linux host.
2. Maak het `.env`-bestand aan:
   ```bash
   cp .env.example .env
   nano .env
   ```
   Vul voor elke `CHANGE_ME_*` variabele een eigen wachtwoord in en stel `BOOKSTACK_APP_URL` in op `http://<IP-VAN-JE-HOST>:8081`.
3. Zorg dat het database-initscript uitvoerbaar is:
   ```bash
   chmod +x db/init/01-init.sh
   ```
4. Start de stack:
   ```bash
   docker compose up -d
   ```
5. Wacht tot `itsupport-mariadb` de status `(healthy)` heeft:
   ```bash
   docker compose ps
   ```

## 2. Eerste configuratie per service

### A. GLPI (Ticketing) - `http://<HOST-IP>:8080`
1. Open `http://<HOST-IP>:8080` en kies je taal (Nederlands of Engels), ga akkoord met de licentie en klik op **Install**.
2. Controleer of alle systeemvereisten groen zijn en klik op **Continue**.
3. Vul de databasegegevens in:
   - **SQL server:** `db`
   - **SQL user:** waarde van `GLPI_DB_USER` (standaard `glpi_user`)
   - **SQL password:** waarde van `GLPI_DB_PASS` uit `.env`
4. Kies de bestaande database `glpi` en rond de wizard af.
5. Log in met standaard account `glpi` / `glpi` en wijzig het wachtwoord.
6. Maak een testticket aan via **Assistance > Tickets > Add** om de werking te testen.

### B. BookStack (Wiki / Knowledge Base) - `http://<HOST-IP>:8081`
1. Open `http://<HOST-IP>:8081`. De database-tabellen zijn automatisch aangemaakt bij het opstarten.
2. Log in met `admin@admin.com` / `password` en wijzig direct het wachtwoord in je profiel.
3. Maak een **Book** (bijv. *IT Support Handleidingen*), voeg een **Page** toe en upload een bijlage (via het paperclip-icoon **Attachments**) om het delen van artikels en bestanden te testen.

### C. Uptime Kuma (Statuspagina) - `http://<HOST-IP>:3001`
1. Open `http://<HOST-IP>:3001` en maak een admin-account aan.
2. Voeg de volgende monitors toe (**Add New Monitor**):
   - **GLPI Ticketing:** Type `HTTP(s)`, URL `http://glpi:80`, Heartbeat `20` sec.
   - **BookStack Wiki:** Type `HTTP(s)`, URL `http://bookstack:80`, Heartbeat `20` sec.
   - **MariaDB Database:** Type `TCP Port`, Hostname `db`, Port `3306`, Heartbeat `20` sec.
   - *(Optioneel)* **Externe / Fictieve service:** bijv. `HTTP(s)` naar `https://www.howest.be`.
3. Ga naar **Status Pages > New Status Page**, geef een titel (bijv. *IT Support Status*), voeg een groep toe en plaats alle monitors erin. Sla op: de statuspagina is nu publiek zichtbaar.

## 3. Alerting configureren en bewijzen (Uptime Kuma + Mailpit)

1. Ga in Uptime Kuma naar **Settings > Notifications > Setup Notification**:
   - **Notification Type:** `Email (SMTP)`
   - **Friendly Name:** `Mailpit IT Alerts`
   - **Hostname:** `mailpit`
   - **Port:** `1025`
   - **Security:** `None`
   - **Ignore TLS Error:** aangevinkt
   - **From Email:** `alerts@itsupport.local`
   - **To Email:** `admin@itsupport.local`
   - Zet **Default enabled** aan en klik op **Test** en daarna **Save**.
2. Open Mailpit op `http://<HOST-IP>:8025`: de testmail van Uptime Kuma verschijnt direct in de inbox.
3. **Live uitvaltest (ook voor de demo-video):**
   - Stop een service op de VM:
     ```bash
     docker compose stop bookstack
     ```
   - Binnen 20-30 seconden gaat BookStack op rood in Uptime Kuma en verschijnt een **DOWN alert-mail** in Mailpit (`:8025`).
   - Herstart de service:
     ```bash
     docker compose start bookstack
     ```
   - Binnen 20-30 seconden komt BookStack terug op groen en verschijnt een **UP recovery-mail** in Mailpit.

## 4. Backup en restore van MariaDB

### Backup maken
```bash
mkdir -p backups
docker compose exec -T db sh -c 'mariadb-dump -u root -p"$MARIADB_ROOT_PASSWORD" --all-databases' > backups/backup_$(date +%F).sql
```

### Restore uitvoeren
```bash
docker compose exec -T db sh -c 'mariadb -u root -p"$MARIADB_ROOT_PASSWORD"' < backups/backup_YYYY-MM-DD.sql
```

## 5. Troubleshooting

- **Container status bekijken:** `docker compose ps`
- **Logs van een specifieke service bekijken:** `docker compose logs -f db` (of `bookstack`, `glpi`, `uptime-kuma`, `mailpit`)
- **Compose-configuratie valideren:** `docker compose config`
- **Volledig schoon opnieuw testen (let op: wist alle volumes en data):**
  ```bash
  docker compose down -v
  docker compose up -d
  ```
- **Port-conflict op host:** Pas de poorten (`GLPI_PORT`, `BOOKSTACK_PORT`, `UPTIME_KUMA_PORT`, `MAILPIT_UI_PORT`) aan in `.env` en herstart met `docker compose up -d`.
