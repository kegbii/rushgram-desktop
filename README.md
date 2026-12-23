# RushGram Desktop (O10.1 / layer 233)

Форк [Telegram Desktop](https://github.com/telegramdesktop/tdesktop) с ребрендингом
под RushGram и фиксированным сервером по умолчанию.

## Что сделано

Сервер RushGram (telesrv на `iamxvbaba/td` v1.9.0) понимает только MTProto
**слой 233** (официальный Telegram Desktop уже на 237+), поэтому клиент собран из
ветки `tdesktop-v6.7.2-owpengram` (O10.1, layer 233) — с перебрендированными
фирменными строками:

- `Telegram` → `RushGram`, `Telegram Desktop` → `RushGram Desktop`;
- домены `telegram.org` / `web.telegram.org` / `t.me` / `tdesktop.com` не тронуты
  (логин, веб, ссылки, апдейтер tdesktop остаются рабочими);
- `fragment` / `owpengram.org` / `owpg://` → заглушки (фичи не нашего сервера);
- имена бинарников/бандла: `RushGram.exe`, `Updater.exe`, `com.rushgram.desktop`;
- адрес сервера по умолчанию настраивается при сборке, RSA-ключ тянется из
  `/owpengram/server-info` на момент сборки;
- автообновление → GitHub Releases этого репозитория.

Код апстрима не хранится — workflow клонирует его сам и применяет патч
`overlay/rebrand_rush.sh`.

## Сборка

Actions → **Build RushGram (Windows x64)** → *Run workflow* (опционально указать
номер билда). На выходе — `RushGram-Setup-x64.exe` + portable zip в Releases.

> Сборка Windows долгая (Qt/FFmpeg/библиотеки кэшируются после первого прогона).

## Исходники

- База: https://github.com/ottergram/owpengram-desktop-client (ветка
  `tdesktop-v6.7.2-owpengram`, O10.1).
- Патч ребренда: [`overlay/rebrand_rush.sh`](overlay/rebrand_rush.sh).
