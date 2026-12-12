#!/bin/bash
# Creates the test database (Doctrine appends "_test" in the test environment).
# Runs only on the first start with an empty data volume.
set -e

mysql -uroot -p"${MYSQL_ROOT_PASSWORD}" <<-SQL
    CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}_test\`;
    GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}_test\`.* TO '${MYSQL_USER}'@'%';
    FLUSH PRIVILEGES;
SQL
