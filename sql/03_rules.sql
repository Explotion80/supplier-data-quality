INSERT INTO dq.validation_rule (rule_code, category, severity, description) VALUES
    ('ID_MISSING',      'Kompletność', 'CRITICAL', 'Brak identyfikatora dostawcy'),
    ('ID_FORMAT',       'Format',      'HIGH',     'Identyfikator w złym formacie (wzór: SUP-000123)'),
    ('NAME_MISSING',    'Kompletność', 'CRITICAL', 'Brak nazwy dostawcy'),
    ('NIP_MISSING',     'Kompletność', 'HIGH',     'Brak NIP (PL) lub numeru VAT (DE)'),
    ('NIP_INVALID',     'Poprawność',  'CRITICAL', 'NIP ma złą długość lub cyfrę kontrolną'),
    ('EMAIL_INVALID',   'Format',      'MEDIUM',   'Niepoprawny adres e-mail'),
    ('POSTAL_INVALID',  'Format',      'MEDIUM',   'Niepoprawny kod pocztowy'),
    ('ADDRESS_MISSING', 'Kompletność', 'MEDIUM',   'Brak adresu (ulica, miasto, kod pocztowy)'),
    ('COUNTRY_INVALID', 'Format',      'MEDIUM',   'Niepoprawny kod kraju (PL lub DE)'),
    ('DATE_INVALID',    'Format',      'LOW',      'Data rejestracji nieczytelna lub z przyszłości'),
    ('DUPLICATED_NIP',  'Unikalność',  'HIGH',     'Ten sam NIP lub numer VAT u kilku dostawców'),
    ('DUPLICATED_NAME', 'Unikalność',  'MEDIUM',   'Ta sama nazwa u kilku dostawców'),
    ('IBAN_INVALID',    'Poprawność',  'HIGH',     'IBAN ma złą długość lub sumę kontrolną'),
    ('SPEND_MISSING',   'Kompletność', 'LOW',      'Brak rocznej wartości zakupów lub wartość ujemna');

-- Stały, przykładowy kurs projektu
INSERT INTO clean.fx_rate (currency_code, rate_to_pln, rate_date) VALUES
    ('PLN', 1.0000, '2026-12-30'),
    ('EUR', 4.2500, '2026-12-30');