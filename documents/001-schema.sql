--liquibase formatted sql

--changeset fumiga:documents-001-schema
-- Dominio documents (ADR-004): certificados y configuracion de la empresa. Dueno: fumiga-plagas-documents-service.
CREATE SCHEMA IF NOT EXISTS documents;

-- HU-ADM-014: una sola fila con los datos que salen en cada certificado.
CREATE TABLE documents.settings (
    id                      SMALLINT PRIMARY KEY DEFAULT 1 CHECK (id = 1),
    company_name            VARCHAR(150) NOT NULL,
    nit                     VARCHAR(20)  NOT NULL,
    address                 VARCHAR(200) NOT NULL,
    city                    VARCHAR(80)  NOT NULL,
    phone                   VARCHAR(40),
    email                   VARCHAR(150),
    sanitary_license        VARCHAR(120),
    technical_lead_name     VARCHAR(150) NOT NULL,
    technical_lead_license  VARCHAR(80)  NOT NULL,
    updated_at              TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE SEQUENCE documents.certificate_seq;

-- RN-DOC-01: un certificado por orden finalizada. snapshot = todo lo que se imprime (no cambia si cambian los datos de origen).
CREATE TABLE documents.certificate (
    id                 UUID PRIMARY KEY,
    number             VARCHAR(20)  NOT NULL UNIQUE,
    order_id           UUID         NOT NULL UNIQUE,
    order_code         VARCHAR(20)  NOT NULL,
    customer_id        UUID         NOT NULL,
    site_id            UUID         NOT NULL,
    service_date       DATE         NOT NULL,
    valid_until        DATE         NOT NULL,
    status             VARCHAR(10)  NOT NULL DEFAULT 'valid' CHECK (status IN ('valid', 'revoked')),
    revoked_reason     VARCHAR(300),
    verification_code  VARCHAR(20)  NOT NULL UNIQUE,
    snapshot           JSONB        NOT NULL,
    issued_at          TIMESTAMPTZ  NOT NULL DEFAULT now()
);
CREATE INDEX certificate_customer_idx ON documents.certificate (customer_id, service_date DESC);

-- ADR-005: eventos ya procesados (la entrega es "al menos una vez").
CREATE TABLE documents.processed_event (
    event_id      UUID PRIMARY KEY,
    processed_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE documents.outbox (
    id            UUID PRIMARY KEY,
    type          VARCHAR(100) NOT NULL,
    version       INT NOT NULL DEFAULT 1,
    payload       JSONB NOT NULL,
    occurred_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    published_at  TIMESTAMPTZ
);
--rollback DROP SCHEMA documents CASCADE;
