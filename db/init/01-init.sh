#!/bin/sh
set -eu

echo "[init] Creating isolated databases and least-privilege users for BookStack and GLPI..."

mariadb -u root -p"${MARIADB_ROOT_PASSWORD}" <<-EOSQL
    CREATE DATABASE IF NOT EXISTS \`${BOOKSTACK_DB_NAME}\`
        CHARACTER SET utf8mb4
        COLLATE utf8mb4_unicode_ci;

    CREATE USER IF NOT EXISTS '${BOOKSTACK_DB_USER}'@'%'
        IDENTIFIED BY '${BOOKSTACK_DB_PASS}';

    GRANT ALL PRIVILEGES ON \`${BOOKSTACK_DB_NAME}\`.*
        TO '${BOOKSTACK_DB_USER}'@'%';

    CREATE DATABASE IF NOT EXISTS \`${GLPI_DB_NAME}\`
        CHARACTER SET utf8mb4
        COLLATE utf8mb4_unicode_ci;

    CREATE USER IF NOT EXISTS '${GLPI_DB_USER}'@'%'
        IDENTIFIED BY '${GLPI_DB_PASS}';

    GRANT ALL PRIVILEGES ON \`${GLPI_DB_NAME}\`.*
        TO '${GLPI_DB_USER}'@'%';

    GRANT SELECT ON mysql.time_zone_name
        TO '${GLPI_DB_USER}'@'%';

    FLUSH PRIVILEGES;
EOSQL

echo "[init] Databases and users initialized successfully."
