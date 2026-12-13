--liquibase formatted sql

-- DCL (2026-12-13): el servicio documents se conecta con su propio rol, documents_app, que solo puede leer y escribir datos
-- de su esquema. No crea ni cambia tablas (eso lo hace Liquibase con el usuario dueno) ni ve los otros esquemas.
-- La clave del rol NO va aqui: la pone infra (deploy/db-roles.sh) desde el .env del servidor.

--changeset fumiga:documents-100-app-role splitStatements:false
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'documents_app') THEN
        CREATE ROLE documents_app NOLOGIN;
    END IF;
    EXECUTE format('GRANT CONNECT ON DATABASE %I TO documents_app', current_database());
END
$$;
--rollback DROP OWNED BY documents_app; DROP ROLE IF EXISTS documents_app;

--changeset fumiga:documents-100-app-grants runOnChange:true
GRANT USAGE ON SCHEMA documents TO documents_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA documents TO documents_app;
GRANT USAGE, SELECT, UPDATE ON ALL SEQUENCES IN SCHEMA documents TO documents_app;
-- Las tablas y secuencias que Liquibase cree despues en este esquema quedan con los mismos permisos.
ALTER DEFAULT PRIVILEGES IN SCHEMA documents GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO documents_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA documents GRANT USAGE, SELECT, UPDATE ON SEQUENCES TO documents_app;
--rollback REVOKE ALL ON ALL TABLES IN SCHEMA documents FROM documents_app; REVOKE ALL ON ALL SEQUENCES IN SCHEMA documents FROM documents_app; REVOKE USAGE ON SCHEMA documents FROM documents_app;
