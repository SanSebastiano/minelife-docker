# Minelife Docker

Lokale Entwicklungsumgebung für Minelife: Datenbank, Redis, RabbitMQ und die Container für API, später Website, Minecraft-Server und Discord-Bot.

## Voraussetzungen

- Docker Desktop mit WSL 2
- Die Repositories liegen nebeneinander in einem Arbeitsbereich, z. B. `minelife-docker` neben `minelife-api`

## Dienste

| Container | Image | Erreichbar unter |
|---|---|---|
| `api` | `php:8.5-fpm` (eigener Build) mit Composer 2.11 | intern `api:9000` |
| `api-nginx` | `nginx:1.30-alpine` | http://localhost:8000 |
| `db` | `mysql:8.4` | `localhost:3306` |
| `redis` | `redis:8.12` | `localhost:6379` |
| `rabbitmq` | `rabbitmq:4.4-management` | `localhost:5672`, Weboberfläche http://localhost:15672 |

Die verbindlichen Versionen stehen im Konzeptdokument `Minelife – Stack.md`.

Zugangsdaten für die Entwicklung stehen in `.env` (z. B. Benutzer `minelife`, Passwort `minelife`). Datenbanken: `minelife` und `minelife_test`. Alle Zeiten in UTC.

## Befehle

Alle Befehle im Ordner `minelife-docker` ausführen.

| Zweck | Befehl |
|---|---|
| Starten (beim ersten Mal mit Build) | `docker compose up -d --build` |
| Status und Healthchecks | `docker compose ps` |
| Logs | `docker compose logs -f api` |
| Stoppen | `docker compose down` |
| **Zurücksetzen** inkl. aller Daten | `docker compose down -v` |
| Image der api neu bauen | `docker compose build api` |
| Composer | `docker compose run --rm api composer install` |
| PHP / Symfony-Konsole | `docker compose run --rm api php bin/console …` |
| Shell in der api | `docker compose exec api bash` |
| MySQL-Konsole | `docker compose exec db mysql -uminelife -pminelife minelife` |

Die Test-Datenbank wird nur beim ersten Start mit leerem Volume angelegt. Fehlt sie, hilft `docker compose down -v` und ein neuer Start.

## Eigene Einstellungen

Docker Compose liest `.env` automatisch. Eigene Werte (z. B. andere Ports, wenn 3306 schon belegt ist) gehören in eine `compose.override.yaml`. Compose lädt sie automatisch, sie kommt nicht ins Repository:

```yaml
services:
  db:
    ports: !override
      - "3307:3306"
```

## Xdebug

Xdebug ist installiert, aber standardmäßig aus (`XDEBUG_MODE=off`). Einschalten per `compose.override.yaml`:

```yaml
services:
  api:
    environment:
      XDEBUG_MODE: debug
```

Danach `docker compose up -d api`. Xdebug verbindet sich mit `host.docker.internal:9003`, gestartet wird per Trigger (z. B. Browser-Erweiterung oder `XDEBUG_TRIGGER`). In PhpStorm das Path Mapping `minelife-api` → `/var/www/api` setzen.
