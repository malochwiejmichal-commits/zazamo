# ZaZaMo: asystent terapeuty (wersja serwerowa)

Adres produkcyjny: **https://zazamo.co** · Interfejs: polski i angielski (przełącznik PL/EN).

Aplikacja dla terapeutów jąkania u dzieci: pacjenci, plan terapii, spotkania i pomiary, notatki, dokumenty dla rodziców/szkoły/poradni,
asystent odpowiadający wyłącznie na podstawie bazy wiedzy (książki prof. Tarkowskiego) ze wskazaniem źródła i strony.

## Uruchomienie
    ./start.sh                         # Python 3.10+; otwórz http://localhost:8000
    export ANTHROPIC_API_KEY=...       # opcjonalnie: włącza asystenta AI (bez klucza: wyszukiwanie fragmentów, plan z szablonu)

Dane administratora z pierwszego uruchomienia wypisuje `start.sh` (w paczce z projektu konto już istnieje, dane są w osobnym pliku).
Kolejnych terapeutów dodajesz zaproszeniem: Administracja → Użytkownicy.

## Język interfejsu (PL/EN)
- Przełącznik **PL / EN** jest na górnym pasku, na ekranie logowania i w „Moje konto”. Wybór zapamiętuje przeglądarka;
  przy pierwszej wizycie język wynika z ustawień przeglądarki (polska przeglądarka → PL, każda inna → EN).
- Teksty interfejsu: `web/static/app.js` (funkcja `L("polski", "English")`, słownik wartości klinicznych `EN`).
- Komunikaty API: `app/server.py` (`EN_ERR`), na podstawie nagłówka `x-lang: en`.
- Asystent AI w wersji EN odpowiada po angielsku, tłumacząc polskie źródła; plany i dokumenty też powstają po angielsku.
- Baza wiedzy pozostaje polska. Bez klucza API wyszukiwanie działa najlepiej na polskich słowach.

## Wdrożenie na zazamo.co (Ubuntu, nginx)
1. DNS u rejestratora domeny: rekord **A** dla `zazamo.co` i `www.zazamo.co` → IP serwera.
2. Pliki aplikacji do `/opt/zazamo`, użytkownik usługi i środowisko:

       sudo apt install -y python3-venv nginx certbot python3-certbot-nginx sqlite3 poppler-utils
       sudo useradd --system --home /opt/zazamo zazamo
       sudo unzip ZaZaMo-zazamo.co.zip -d /opt && sudo chown -R zazamo:zazamo /opt/zazamo
       cd /opt/zazamo && sudo -u zazamo python3 -m venv .venv && sudo -u zazamo .venv/bin/pip install -r requirements.txt
3. Konfiguracja: `sudo cp deploy/zazamo.env.example /etc/zazamo.env && sudo chmod 600 /etc/zazamo.env`, wpisz klucz `ANTHROPIC_API_KEY`
   (`ZAZAMO_URL=https://zazamo.co` jest już ustawione).
4. Usługa: `sudo cp deploy/zazamo.service /etc/systemd/system/ && sudo systemctl enable --now zazamo`
5. nginx i HTTPS:

       sudo cp deploy/nginx-zazamo.conf /etc/nginx/sites-available/zazamo
       sudo ln -s /etc/nginx/sites-available/zazamo /etc/nginx/sites-enabled/ && sudo nginx -t && sudo systemctl reload nginx
       sudo certbot --nginx -d zazamo.co -d www.zazamo.co
6. Kopie bazy: `deploy/backup.sh` w cronie (np. `0 3 * * * /opt/zazamo/deploy/backup.sh`).
7. Sprawdzenie: `python3 tests/smoke.py EMAIL HASŁO https://zazamo.co`

## Baza wiedzy
- `sources/catalog.json` – lista źródeł (id, plik, tytuł, autorzy, rodzaj).
- `sources/raw/` – oryginały (PDF/DOC/DOCX/ODT); `sources/text/`, `sources/ocr/` – wyciągnięty tekst.
- Nowe źródło: wrzuć plik do `sources/raw/`, dopisz wpis w `catalog.json`, potem
      python -m app.cli extract NAZWA     # tekst z PDF/DOC/ODT
      ./ocr.sh NAZWA                      # gdy PDF to skan (tesseract + język pol)
      python -m app.cli ingest            # przebudowa indeksu
- Wyszukiwanie: SQLite FTS5 (BM25) z prostą polską stemizacją; z kluczem API zapytanie jest dodatkowo rozszerzane o synonimy.

## Testy
    python3 tests/smoke.py EMAIL HASŁO   # test całego API na działającym serwerze

## Struktura
- `app/server.py` – API (/api/...) i serwowanie interfejsu z `web/`
- `app/kb.py` – ekstrakcja, podział na fragmenty, indeks, wyszukiwanie
- `app/ai.py` – Claude (claude-opus-5-5): odpowiedzi, plany (JSON), dokumenty; tryb bez AI
- `app/clinical.json` – objawy, metody, odbiorcy dokumentów, plany abonamentu, domyślny plan terapii
- Płatności: na razie symulacja (bez Stripe).
