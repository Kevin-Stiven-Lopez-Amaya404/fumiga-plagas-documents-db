--liquibase formatted sql

--changeset fumiga:documents-003-expiry-notice
-- RN-DOC-07: avisos de vencimiento ya enviados (uno por certificado y umbral: 30 y 15 dias). Evita repetir el correo.
CREATE TABLE documents.expiry_notice (
    certificate_id  UUID NOT NULL REFERENCES documents.certificate (id),
    days_before     INT  NOT NULL CHECK (days_before IN (30, 15)),
    notified_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (certificate_id, days_before)
);
CREATE INDEX certificate_valid_until_idx ON documents.certificate (valid_until) WHERE status = 'valid';
--rollback DROP INDEX documents.certificate_valid_until_idx; DROP TABLE documents.expiry_notice;
