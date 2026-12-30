# Supplier Data Quality Management System

System kontroli jakości danych dostawców.

> Projekt w budowie. Firma i wszystkie dane są fikcyjne.

## Problem biznesowy

NordTrade łączy bazy dostawców oddziałów PL i DE przed wdrożeniem nowego ERP. 
Nowe dane mogą zostać wprowadzone błędnie: brakujące dane, duplikaty, złe numery NIP, błędna data.

## Co robi system

Sprawdza poprawność wszystkich danych i wyszukuje błędne rekordy. Następnie są one naprawiane i przesyłane dalej.

## Technologie

Python, pandas, PostgreSQL, SQL, Docker Compose, Power BI

## Struktura repozytorium

- `data/raw/` – syntetyczne pliki źródłowe CSV i JSON
- `sql/` – schemat bazy, reguły i widoki
- `src/` – kod Pythona
- `tests/` – testy pytest
- `powerbi/` – dashboard
- `docs/` – dokumentacja

## Status

- [x] Analiza wymagań i architektura
- [x] Struktura repozytorium
- [ ] Projekt bazy danych
- [ ] Dane testowe
- [ ] Import, walidacja i czyszczenie
- [ ] Dashboard Power BI