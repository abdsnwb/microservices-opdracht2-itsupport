# IT Support Stack (Opdracht 2 - Microservices)

- **GitHub:** https://github.com/abdsnwb/microservices-opdracht2-itsupport
- **Demo-video:** [video_opdracht_2_microservices_abd_lamhamdi.mp4](https://studenthowest-my.sharepoint.com/:v:/r/personal/abd_lamhamdi_student_howest_be/_layouts/15/stream.aspx?id=%2Fpersonal%2Fabd%5Flamhamdi%5Fstudent%5Fhowest%5Fbe%2FDocuments%2FSNWB%2FSNWB%20S3%2FMicroservices%2FOpdrachten%2FOpdracht%202%20%2D%20Containerized%20IT%20support%20oplossing%2Fom%20in%20te%20dienen%2Fvideo%5Fopdracht%5F2%5Fmicroservices%5Fabd%5Flamhamdi%2Emp4&share=cQpL1JR14Ph8RJ%5Frv3Lvw1WWEgUDtkshEENizdjIVA0MB%2DOE9w)

Deze Docker Compose opstelling levert een volledige IT support omgeving die met een enkel commando op elke Docker host opstart.

## Inbegrepen services

| Service | Container | Doel | Standaard URL |
| :--- | :--- | :--- | :--- |
| **GLPI** | `itsupport-glpi` | Ticketing systeem | `http://<HOST-IP>:8080` |
| **BookStack** | `itsupport-bookstack` | Wiki / Knowledge Base (artikels en bestanden) | `http://<HOST-IP>:8081` |
| **Uptime Kuma** | `itsupport-uptime-kuma` | Statuspagina en live monitoring + alerts | `http://<HOST-IP>:3001` |
| **Mailpit** | `itsupport-mailpit` | Lokale SMTP-server en web-inbox voor alerts | `http://<HOST-IP>:8025` |
| **MariaDB 11.7.2** | `itsupport-mariadb` | Aparte database-container voor GLPI en BookStack | Enkel intern (`backend` netwerk) |

## Vereisten

- Linux host (of VM) met **Docker Engine** en **Docker Compose v2** (`docker compose version`).
- Vrije poorten op de host: `8080`, `8081`, `3001`, `8025` (aanpasbaar in `.env`).

## Snelstart op een nieuwe Docker host

1. **Ga naar de projectmap:**
   ```bash
   cd it-support-stack
   ```

2. **Maak het `.env`-bestand aan vanuit de template:**
   ```bash
   cp .env.example .env
   nano .env
   ```
   Vervang alle `CHANGE_ME_*` waarden door sterke wachtwoorden, genereer een `BOOKSTACK_APP_KEY` met `echo "base64:$(openssl rand -base64 32)"`, en pas `BOOKSTACK_APP_URL` aan naar het IP-adres van je Docker host (bijvoorbeeld `http://192.168.125.138:8081`).

3. **Start alle containers op:**
   ```bash
   docker compose up -d
   ```

4. **Controleer of alle containers draaien en de database `healthy` is:**
   ```bash
   docker compose ps
   ```

5. **Open de webinterfaces in je browser:**
   - **GLPI (Ticketing):** `http://<HOST-IP>:8080` (eerste keer korte installatiewizard, zie `docs/proceduraal.md`)
   - **BookStack (Wiki):** `http://<HOST-IP>:8081` (standaard login: `admin@admin.com` / `password` - wijzig dit direct na inloggen)
   - **Uptime Kuma (Statuspagina):** `http://<HOST-IP>:3001`
   - **Mailpit (Alert-inbox):** `http://<HOST-IP>:8025`

## Verdere documentatie

- **Informationele documentatie (architectuur, keuzes en security):** [docs/informationeel.md](docs/informationeel.md)
- **Procedurale documentatie (configuratie, alerts testen, backup/restore en troubleshooting):** [docs/proceduraal.md](docs/proceduraal.md)
