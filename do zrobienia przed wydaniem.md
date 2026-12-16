# Do zrobienia przed wydaniem

Rzeczy do zrobienia poza kodem: w panelach Supabase i Apple oraz do sprawdzenia na telefonie.

## Logowanie (Supabase)

- [ ] **Szablony e-maili z kodem.** W panelu Supabase: Authentication → Email Templates. Dopisz `{{ .Token }}` do dwóch szablonów:
  - **Confirm signup**, czyli pierwszy e-mail do nowej osoby,
  - **Magic Link**, czyli e-mail do osoby, która już ma konto.

  Przykładowa treść: „Twój kod do Activehood: {{ .Token }}. Kod jest ważny przez godzinę.” Bez tego wiadomość zawiera tylko link, a aplikacja czeka na 6-cyfrowy kod.
- [ ] **Długość kodu: 6 cyfr.** Authentication → Providers → Email → „Email OTP Length”. Domyślnie jest 6, a aplikacja przyjmuje dokładnie 6 cyfr.
- [ ] **Własna poczta (SMTP).** Authentication → SMTP Settings, np. Resend, Postmark albo Brevo. Wbudowana poczta Supabase wysyła tylko kilka wiadomości na godzinę, co wystarczy do testów, ale nie dla użytkowników. Nadawcą powinien być adres w domenie aplikacji, np. `kontakt@activehood.pl`.
- [ ] **Test na telefonie.** Zaloguj się na swój adres. Sprawdź, czy kod przychodzi, czy iOS podpowiada go nad klawiaturą, czy ulubione przenoszą się na konto oraz jak działa wylogowanie i usuwanie konta.

## App Store (Apple)

- [ ] **Konto Apple Developer** (99 USD/rok) potrzebne do TestFlight i publikacji.
- [ ] **Ikona aplikacji i ekran startowy.** Teraz są domyślne, z Fluttera.
- [ ] **Polityka prywatności** pod publicznym adresem. Musi opisywać, że aplikacja:
  - używa lokalizacji tylko w trakcie korzystania i nie zapisuje jej na serwerze,
  - przechowuje adres e-mail do logowania,
  - zapisuje ulubione na koncie,
  - pozwala usunąć konto w zakładce Konto.
- [ ] **„Nutrition label”** w App Store Connect, czyli deklaracja danych: e-mail (konto), lokalizacja przybliżona i dokładna (funkcje aplikacji, bez śledzenia).
- [ ] **Wersja testowa w TestFlight** i sprawdzenie na prawdziwym iPhonie: zgoda na lokalizację, mapa, logowanie, duży tekst i tryb ciemny.

## Dane

- [ ] **Zajęcia ze stron www dla nowych miast:** Łódź, Lublin, Szczecin, Bydgoszcz. Dziś są tam same obiekty, prawie bez zajęć.
- [ ] **Przegląd obiektów niesportowych z OSM:** np. „budynek A”, laser tag, gokarty, bilard, cyrk. Ukrywa się je tak jak w migracji `20261216_hide_flagged_places.sql`.
