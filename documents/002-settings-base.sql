--liquibase formatted sql

--changeset fumiga:documents-002-settings-base
-- Datos de la empresa (docs/06-data). El responsable tecnico esta POR CONFIRMAR con el dueno: se cambia en Configuracion.
INSERT INTO documents.settings (company_name, nit, address, city, phone, email, sanitary_license, technical_lead_name, technical_lead_license)
VALUES ('Fumiga Plagas S.A.S.', '901.884.210-9', 'Calle 80 # 69-70, Bodega 12', 'Bogota', '+57 601 745 2200',
        'servicio@fumigaplagas.co', 'Concepto sanitario favorable SDS 2026-0418', 'Ing. Mauricio Restrepo', 'Matricula profesional 25202-118934');
--rollback DELETE FROM documents.settings;
