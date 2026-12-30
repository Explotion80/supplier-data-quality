-- 1. Partia importu: jeden wiersz = jedna próba wczytania pliku
CREATE TABLE dq.import_batch (
    batch_id       BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source_system  VARCHAR(20)  NOT NULL CHECK (source_system IN ('ERP_PL', 'ERP_DE', 'PORTAL')),
    branch_code    CHAR(2)      CHECK (branch_code IN ('PL', 'DE')),
    file_name      TEXT         NOT NULL,
    file_format    VARCHAR(10)  NOT NULL CHECK (file_format IN ('CSV', 'JSON')),
    file_hash      CHAR(64)     NOT NULL,
    imported_at    TIMESTAMPTZ  NOT NULL DEFAULT now(),
    rows_total     INTEGER      NOT NULL DEFAULT 0 CHECK (rows_total >= 0),
    rows_loaded    INTEGER      NOT NULL DEFAULT 0 CHECK (rows_loaded >= 0),
    status         VARCHAR(20)  NOT NULL DEFAULT 'RUNNING'
                   CHECK (status IN ('RUNNING', 'SUCCESS', 'FAILED')),
    error_message  TEXT,
    CHECK (rows_loaded <= rows_total)
);

-- Ten sam plik można wczytać ponownie tylko wtedy, gdy poprzednia próba się nie udała
CREATE UNIQUE INDEX uq_import_batch_file_hash
    ON dq.import_batch (file_hash)
    WHERE status <> 'FAILED';



-- 2. Dane surowe: wszystko jako tekst, bez poprawek
CREATE TABLE raw.supplier_raw (
    raw_id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    batch_id            BIGINT       NOT NULL REFERENCES dq.import_batch (batch_id),
    source_row_number   INTEGER      NOT NULL CHECK (source_row_number > 0),
    source_supplier_id  TEXT,
    name                TEXT,
    nip                 TEXT,
    email               TEXT,
    phone               TEXT,
    street              TEXT,
    city                TEXT,
    postal_code         TEXT,
    country             TEXT,
    registration_date   TEXT,
    iban                TEXT,
    annual_spend        TEXT,
    currency            TEXT,
    row_hash            CHAR(64)     NOT NULL,
    loaded_at           TIMESTAMPTZ  NOT NULL DEFAULT now(),
    UNIQUE (batch_id, source_row_number)
);

-- Indeks: "czy ten dostawca miał już identyczny wiersz?"
CREATE INDEX ix_supplier_raw_supplier_hash
    ON raw.supplier_raw (source_supplier_id, row_hash);


-- 3. Dane oczyszczone: dokładnie jeden wiersz na wiersz surowy
CREATE TABLE clean.supplier_clean (
    clean_id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    raw_id             BIGINT         NOT NULL UNIQUE REFERENCES raw.supplier_raw (raw_id),
    supplier_id        TEXT,
    branch_code        CHAR(2)        CHECK (branch_code IN ('PL', 'DE')),
    name               TEXT,
    name_normalized    TEXT,
    nip                TEXT,
    email              TEXT,
    phone              TEXT,
    street             TEXT,
    city               TEXT,
    postal_code        TEXT,
    country_code       CHAR(2),
    registration_date  DATE,
    iban               TEXT,
    annual_spend       NUMERIC(14, 2),
    currency_code      CHAR(3),
    needs_review       BOOLEAN        NOT NULL DEFAULT FALSE,
    cleaned_at         TIMESTAMPTZ    NOT NULL DEFAULT now()
);

-- Indeks do szybszego szukania duplikatów NIP
CREATE INDEX ix_supplier_clean_nip ON clean.supplier_clean (nip);


-- 4. Kurs wymiany na PLN
CREATE TABLE clean.fx_rate (
    currency_code  CHAR(3)         PRIMARY KEY,
    rate_to_pln    NUMERIC(10, 4)  NOT NULL CHECK (rate_to_pln > 0),
    rate_date      DATE            NOT NULL
);

-- 5. Słownik reguł jakości
CREATE TABLE dq.validation_rule (
    rule_code    VARCHAR(30)  PRIMARY KEY,
    category     VARCHAR(30)  NOT NULL
                 CHECK (category IN ('Kompletność', 'Format', 'Poprawność', 'Unikalność')),
    severity     VARCHAR(10)  NOT NULL
                 CHECK (severity IN ('CRITICAL', 'HIGH', 'MEDIUM', 'LOW')),
    description  TEXT         NOT NULL,
    is_active    BOOLEAN      NOT NULL DEFAULT TRUE
);

-- 6. Wykryte problemy
CREATE TABLE dq.data_quality_issue (
    issue_id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    raw_id              BIGINT       NOT NULL REFERENCES raw.supplier_raw (raw_id),
    rule_code           VARCHAR(30)  NOT NULL REFERENCES dq.validation_rule (rule_code),
    field_name          VARCHAR(50)  NOT NULL,
    invalid_value       TEXT,
    description         TEXT         NOT NULL,
    severity            VARCHAR(10)  NOT NULL
                        CHECK (severity IN ('CRITICAL', 'HIGH', 'MEDIUM', 'LOW')),
    status              VARCHAR(20)  NOT NULL DEFAULT 'OPEN'
                        CHECK (status IN ('OPEN', 'IN_PROGRESS', 'RESOLVED', 'IGNORED')),
    detected_by         VARCHAR(10)  NOT NULL CHECK (detected_by IN ('PYTHON', 'SQL')),
    detected_at         TIMESTAMPTZ  NOT NULL DEFAULT now(),
    resolved_at         TIMESTAMPTZ,
    resolution_comment  TEXT,
    UNIQUE (raw_id, rule_code, field_name),
    -- Data zamknięcia jest wtedy i tylko wtedy, gdy błąd jest zamknięty
    CHECK ((status IN ('RESOLVED', 'IGNORED')) = (resolved_at IS NOT NULL))
);