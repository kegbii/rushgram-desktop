#!/usr/bin/env bash
# Перекраска исходников tdesktop в RushGram. Запускается в CI после клонирования upstream.
set -euo pipefail
ROOT="${1:-.}"
cd "$ROOT"

APP_NAME="RushGram"
APP_FILE="RushGram"

echo "== version.h"
V=Telegram/SourceFiles/core/version.h
sed -i 's|constexpr auto AppId = "{53F49750-6209-4FBF-9CA8-7A333C87D1ED}"_cs;|constexpr auto AppId = "{A4C1F3D2-7B85-4E61-9F0C-2D8B5E7A1C34}"_cs;|' $V
sed -i 's|constexpr auto AppNameOld = "Telegram Win (Unofficial)"_cs;|constexpr auto AppNameOld = "RushGram"_cs;|' $V
sed -i 's|constexpr auto AppName = "Telegram Desktop"_cs;|constexpr auto AppName = "RushGram"_cs;|' $V
sed -i 's|constexpr auto AppFile = "Telegram"_cs;|constexpr auto AppFile = "RushGram"_cs;|' $V

echo "== windows resources"
RC=Telegram/Resources/winrc/Telegram.rc
sed -i 's|"Telegram FZ-LLC"|"RushGram"|' $RC
sed -i 's|"Telegram Desktop"|"RushGram"|g' $RC

echo "== icons"
for f in "$(dirname "$0")"/art/*; do
  n=$(basename "$f")
  [ -f "Telegram/Resources/art/$n" ] && cp "$f" "Telegram/Resources/art/$n"
done

echo "== user-visible strings"
for L in Telegram/Resources/langs/lang.strings Telegram/Resources/langs/cloud_lang.strings; do
  [ -f "$L" ] && sed -i 's|Telegram Desktop|RushGram|g; s|the official Telegram Desktop app|the RushGram messenger|g' "$L"
done

echo "== source strings (window titles, tray, updater)"
grep -rl "Telegram Desktop" Telegram/SourceFiles | while read -r f; do
  sed -i 's|Telegram Desktop|RushGram|g' "$f"
done
grep -rl 'AppFile\|"Telegram"' Telegram/SourceFiles/platform/win 2>/dev/null | while read -r f; do
  sed -i 's|u"Telegram"_q|u"RushGram"_q|g' "$f"
done

echo "== done"
grep -n "AppName\|AppFile" $V
