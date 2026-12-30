-- warstwy danych: każda ma własny schemat
CREATE SCHEMA raw;       -- dane surowe
CREATE SCHEMA clean;     -- dane oczyszczone
CREATE SCHEMA dq;        -- partie importu, reguły i wykryte błędy
CREATE SCHEMA reporting; -- widoki dla POWER BI