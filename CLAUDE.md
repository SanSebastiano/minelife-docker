# Minelife Docker

Dieses Repository enthält die **lokale Entwicklungsumgebung** von Minelife, einem deutschen Reallife-Roleplay-Minecraft-Server. Es startet alle Dienste, die API, Website, Minecraft-Server und Discord-Bot brauchen, mit genau den Versionen aus dem Stack-Dokument.

## Konzeptdokumente

Alle Planungsdokumente liegen hier:

`C:\Users\sebas\OneDrive\Minecraft\Minelife\Server\Minelife\Server`

Für dieses Repository sind vor allem relevant:

| Dokument | Inhalt |
|---|---|
| `Minelife – Stack.md` | **Verbindliche Versionen und Docker-Images** aller Dienste (Abschnitte 3 und 6) |
| `Minelife – Systemarchitektur.md` | Zusammenspiel der Systeme, Abschnitt 5: lokale Entwicklungsumgebung |
| `Minelife – Entwicklung.md` | Repositories, Arbeitsbereich, Konventionen |
| `Minelife – API.md` | Was die API braucht (Datenbank, Redis, RabbitMQ, Zeitzone UTC) |
| `Minelife – Website-Technik.md` | Was die Website später braucht (Vite, Frontend Channels, Domains) |

**Lies das Stack-Dokument, bevor du ein Image oder eine Version änderst.** Abweichungen werden mit dem Nutzer abgestimmt und im Stack-Dokument nachgetragen.

## Aufbau des Arbeitsbereichs

Alle Repositories liegen nebeneinander in `D:\Development\workspace\Minelife`:

```
Minelife/
├── minelife-docker/        dieses Repository
├── minelife-api/           wird in den Container api eingebunden
├── minelife-website/       später
├── minelife-plugins/       später
└── minelife-discord-bot/   später
```

Die anderen Repositories werden über relative Pfade eingebunden (z. B. `../minelife-api`). Dieses Repository enthält keinen Code der anderen.

## Dienste

### Phase 1 (jetzt)

| Container | Grundlage | Zweck |
|---|---|---|
| **api** | PHP 8.5 mit `pdo_mysql`, `redis`, `amqp`, `intl`, `opcache`, `zip` und Composer | Symfony-API aus `../minelife-api` |
| **db** | `mysql:8.4` | Datenbank, Zeichensatz `utf8mb4`, Zeitzone UTC (`+00:00`) |
| **redis** | `redis:8.12` | Cache, Sitzungen |
| **rabbitmq** | `rabbitmq:4.4-management` | Nachrichten (Symfony Messenger), Weboberfläche für die Entwicklung |

### Später

| Container | Grundlage |
|---|---|
| **website** | PHP 8.5 wie api, dazu Node.js 26 für den Build mit Vite |
| **minecraft** | Paper 26.3 mit Java 25, Plugins aus `../minelife-plugins` |
| **discord-bot** | Node.js 26 |

## Vor dem Bau mit dem Nutzer klären

- **Webserver für PHP:** nginx mit PHP-FPM (klassisch, zwei Container) oder FrankenPHP (ein Container, moderner). Vor- und Nachteile kurz darstellen und entscheiden lassen. Die Entscheidung im Stack-Dokument nachtragen.

## Regeln

- **Versionen und Images** nur aus dem Stack-Dokument, immer mit fester Version (nie `latest`).
- **Zeitzone UTC** in PHP (`date.timezone`) und in MySQL.
- **Zwei Datenbanken:** eine für die Entwicklung, eine für Tests (`_test`).
- **Daten** von MySQL, Redis und RabbitMQ in benannten Volumes, damit sie Neustarts überleben.
- **Healthchecks** für db, redis und rabbitmq. Die api startet erst, wenn sie bereit sind.
- **Composer und PHP-Befehle** laufen im Container, z. B. `docker compose run --rm api composer install`. Auf Windows wird kein PHP gebraucht.
- **Konfiguration** über `.env` mit Standardwerten für die Entwicklung. Eigene Werte in `.env.local`, die nicht ins Repository kommt. Keine echten Zugangsdaten im Repository.
- **Xdebug** nur bei Bedarf, über eine Umgebungsvariable einschaltbar.
- **Einfach halten:** nur Dienste und Einstellungen, die gerade gebraucht werden. Für Docker gibt es keine eigene Coding Guideline, es gelten die allgemeinen Grundsätze: lesbar, dann wartbar, dann performant.

## Hinweis zu Windows

Die Repositories liegen auf `D:\`. Docker Desktop bindet Windows-Ordner über WSL 2 ein, das kann bei Symfony langsam sein, vor allem bei `vendor/` und `var/`. Falls die API spürbar langsam ist: `var/` (und bei Bedarf `vendor/`) in benannte Volumes legen statt aus dem Windows-Ordner einzubinden. Erst messen, dann ändern.

## Konventionen

- Kommentare und Dateinamen auf Englisch, Dokumentation für das Team auf Deutsch
- Commits nach Conventional Commits (`feat:`, `fix:`, `chore:` ...)
- `main` ist immer lauffähig

## Stand und nächste Schritte

Das Repository enthält bisher nur diese Datei und die README. Als Nächstes:

1. **Webserver** mit dem Nutzer klären (siehe oben).
2. **`compose.yaml`** mit db, redis, rabbitmq und api, inklusive Healthchecks, Volumes und Ports.
3. **Dockerfile für api** mit PHP 8.5, den Erweiterungen und Composer.
4. **Prüfen:** Alle Container starten und sind gesund, `docker compose run --rm api php -v` zeigt PHP 8.5, Composer läuft.
5. **README** um die Befehle zum Starten, Stoppen und Zurücksetzen ergänzen.
6. Danach geht es in `minelife-api` mit dem Symfony-Grundgerüst weiter.
