# RushGram Desktop

Клиент мессенджера **RushGram**. База — [owpengram-desktop-client](https://github.com/owpengram/owpengram-desktop-client)
(форк Telegram Desktop, **MTProto API layer 233**), лицензия GPL-3.0.

## Почему база — форк, а не чистый tdesktop

Сервер RushGram (`31.77.156.11:2398`, telesrv на `iamxvbaba/td` v1.9.0) понимает
только слои **до 233**. Чистый tdesktop v7.5.3 собран на layer **237** и на первом
же `invokeWithLayer` получает от сервера:

```
tlprofile: invokeWithLayer selected unsupported exact profile 237
INPUT_REQUEST_INVALID
```

Отсюда были нерабочие QR, `+888` и все запросы. В форке дополнительно уже есть:
вход по e-mail через синтетический номер `+888`, экран выбора сервера, встроенный
апдейтер с кнопкой «Обновить» в Настройках → Продвинутые.

## Что делает `overlay/rebrand_rush.sh`

Запускается в CI поверх клона форка:

- имя/иконки/ресурсы окна → **RushGram** (`core/branding.h`, `version.h`, winrc);
- адрес сервера по умолчанию → `31.77.156.11:2398`, RSA-ключ тянется из
  `http://31.77.156.11:2398/owpengram/server-info` на момент сборки;
- все домены Telegram → **rushgramser.xyz**, в том числе NFT:
  `nft.fragment.com` → `nft.rushgramser.xyz`, `fragment.com` → `rushgramser.xyz`,
  `t.me`/`telegram.me`/`telegram.org`/`tdesktop.com`/`telesrv.net` → `rushgramser.xyz`;
- апдейтер: фид → `api.github.com/repos/kegbii/rushgram-desktop/releases/latest`,
  asset → `RushGram.exe`, теги понимает и `v1`, и `O1`, и `O1.1`.

## Сборка

Workflow `.github/workflows/build-windows.yml`, вручную из Actions или тегом `v*`.
Параметры: `ref` (ветка/тег форка, по умолчанию `O10.1`), `build_number`
(номер релиза, по умолчанию `1`). Секреты: `TDESKTOP_API_ID`, `TDESKTOP_API_HASH`.

`OWPENGRAM_BUILD` = номер релиза: он же сравнивается с тегом при проверке
обновлений, поэтому тег релиза должен ему соответствовать (`build_number=1` → тег `v1`).

## Обновления

Настройки → Продвинутые → «Проверить обновления». Клиент скачивает `RushGram.exe`
из последнего релиза, проверяет размер и SHA-256, кладёт рядом с собой и меняет
себя при перезапуске (на Windows — через один UAC-запрос).
