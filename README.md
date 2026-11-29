# fumiga-plagas-documents-db

Migraciones **Liquibase** del esquema `documents` de PostgreSQL. Dueño: [`fumiga-plagas-documents-service`](https://github.com/Kevin-Stiven-Lopez-Amaya404/fumiga-plagas-documents-service) (ADR-004). Ningún otro servicio lee ni escribe este esquema.

- `changelog-master.yaml`: lista ordenada de cambios.
- `documents/0xx-*.sql`: estructura (corre en todos los entornos).
- `documents/002-settings-base.sql`: datos de la empresa (se editan luego en Configuracion).

Reglas: un changeset aplicado **no se edita**; se agrega uno nuevo. Cada changeset lleva su `--rollback`.

Se ejecuta desde [`fumiga-plagas-infra`](https://github.com/Kevin-Stiven-Lopez-Amaya404/fumiga-plagas-infra): `docker compose run --rm liquibase-documents`.
