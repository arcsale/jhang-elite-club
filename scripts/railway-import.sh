#!/bin/sh
# Import install.sql into the Railway MySQL database, using the
# MYSQL* environment variables that Railway injects into the
# service (MYSQLHOST, MYSQLPORT, MYSQLDATABASE, MYSQLUSER,
# MYSQLPASSWORD).
#
# Run it once, after the MySQL service exists, from the Railway
# CLI while linked to the project:
#   railway run sh scripts/railway-import.sh
#
# Or run it from any machine that can reach the Railway MySQL
# host, with the same variables exported first.
set -e
: "${MYSQLHOST:?MYSQLHOST is not set}"
: "${MYSQLDATABASE:?MYSQLDATABASE is not set}"
: "${MYSQLUSER:?MYSQLUSER is not set}"
: "${MYSQLPASSWORD:?MYSQLPASSWORD is not set}"

mysql -h "${MYSQLHOST}" -P "${MYSQLPORT:-3306}" -u "${MYSQLUSER}" -p"${MYSQLPASSWORD}" "${MYSQLDATABASE}" < install.sql
echo "Database imported."
