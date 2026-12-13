# RushGram Desktop

Сборка мессенджера **RushGram** на исходниках Telegram Desktop.

- Исходный код: [telegramdesktop/tdesktop](https://github.com/telegramdesktop/tdesktop),
  лицензия **GPL-3.0** (см. `LEGAL` внутри upstream).
- Перекраска (имя, иконки, ресурсы) — каталог `overlay/`, применяется в сборке
  скриптом `overlay/rebrand.sh`.
- Готовые сборки — в разделе **Releases** и в артефактах запусков Actions.

## Сборка

Workflow `.github/workflows/build-windows.yml`, запускается вручную из вкладки
Actions или пушем тега `v*`. Нужны секреты репозитория:

- `TDESKTOP_API_ID`
- `TDESKTOP_API_HASH`

## Подключение к серверу RushGram

`overlay/patch_server.py` правит `Telegram/SourceFiles/mtproto/mtproto_dc_options.cpp`:

- адреса DC 1–5 → `31.77.156.11:2398` (self-hosted сервер RushGram);
- публичный RSA-ключ сервера берётся из `http://31.77.156.11:2398/owpengram/server-info`
  на момент сборки — это тот же ключ, которым сервер отвечает клиентам.

Хост и порт задаются при запуске workflow (`server_host`, `server_port`).

## Что меняется в коде

`overlay/rebrand.sh` подменяет `AppName`/`AppFile`/`AppId`, ресурсы окна
(CompanyName, ProductName, FileDescription), иконки в `Telegram/Resources/art`
и строки «Telegram Desktop» в языковых файлах и исходниках на «RushGram».

## Лицензия

Производная работа от Telegram Desktop, распространяется под **GPL-3.0**.
Полный текст — в upstream-репозитории, файл `LEGAL`.
