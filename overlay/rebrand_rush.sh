#!/usr/bin/env bash
# RushGram: перекраска форка owpengram-desktop-client (MTProto layer 233).
# Применяется в CI к клону форка. Меняет имена/иконки, все телеграмовские
# домены на rushgramser.xyz, адрес сервера по умолчанию и фид обновлений.
set -euo pipefail
ROOT="$(cd "${1:-.}" && pwd)"
HERE="$(cd "$(dirname "$0")" && pwd)"
DOMAIN="${RUSH_DOMAIN:-rushgramser.xyz}"
cd "$ROOT"

echo "== branding"
B=Telegram/SourceFiles/core/branding.h
sed -i 's|constexpr auto AppName = "OwpenGram Desktop"_cs;|constexpr auto AppName = "RushGram Desktop"_cs;|' $B
sed -i 's|constexpr auto ShortAppName = "OwpenGram"_cs;|constexpr auto ShortAppName = "RushGram"_cs;|' $B
sed -i 's|constexpr auto ApplicationName = "OwpengramDesktop"_cs;|constexpr auto ApplicationName = "RushGramDesktop"_cs;|' $B
sed -i 's|constexpr auto CompanyName = "OwpenGram"_cs;|constexpr auto CompanyName = "RushGram"_cs;|' $B
sed -i 's|org\.owpengram\.desktop|xyz.rushgramser.desktop|g' $B

V=Telegram/SourceFiles/core/version.h
sed -i 's|constexpr auto AppId = "{53F49750-6209-4FBF-9CA8-7A333C87D1ED}"_cs;|constexpr auto AppId = "{A4C1F3D2-7B85-4E61-9F0C-2D8B5E7A1C34}"_cs;|' $V
sed -i 's|constexpr auto AppNameOld = "Telegram Win (Unofficial)"_cs;|constexpr auto AppNameOld = "RushGram"_cs;|' $V
sed -i 's|constexpr auto AppFile = "Telegram"_cs;|constexpr auto AppFile = "RushGram"_cs;|' $V

echo "== windows resources"
RC=Telegram/Resources/winrc/Telegram.rc
if [ -f "$RC" ]; then
  sed -i 's|"OwpenGram Desktop"|"RushGram Desktop"|g; s|"OwpenGram"|"RushGram"|g' $RC
  # RC may now reference ..\RushGram\art\icon256.ico (brand string replacement).
  # Ensure that path exists even if upstream keeps resources under OwpenGram/.
  python3 - <<'PY'
from pathlib import Path
rc = Path('Telegram/Resources/winrc/Telegram.rc')
txt = rc.read_text(encoding='utf-8', errors='ignore')
# If RC references RushGram art but folder is missing, create it from OwpenGram art.
rg = Path('Telegram/Resources/RushGram/art')
ow = Path('Telegram/Resources/OwpenGram/art')
if 'RushGram' in txt and ow.exists():
    rg.mkdir(parents=True, exist_ok=True)
    for f in ow.iterdir():
        dst = rg / f.name
        if not dst.exists():
            dst.write_bytes(f.read_bytes())
# Also normalize any mixed slashes/names by replacing only the resource dir token in paths.
txt2 = txt.replace('..\\\\OwpenGram\\\\art\\\\', '..\\\\RushGram\\\\art\\\\')
if txt2 != txt:
    rc.write_text(txt2, encoding='utf-8')
    print('rc art path normalized to RushGram')
else:
    print('rc art path unchanged')
PY
fi
if [ -f Telegram/Resources/winrc/Updater.rc ]; then
  sed -i 's|Telegram Desktop|RushGram|g' Telegram/Resources/winrc/Updater.rc
fi

echo "== icons"
mkdir -p Telegram/Resources/RushGram/art
for f in "$HERE"/art/*; do
  n=$(basename "$f")
  # source tree may use OwpenGram or RushGram resource folder depending on base
  for dst in Telegram/Resources/OwpenGram/art Telegram/Resources/RushGram/art; do
    if [ -d "$dst" ]; then
      cp "$f" "$dst/$n"
      case "$n" in
        *.png) cp "$f" "$dst/${n%.png}_debug.png" 2>/dev/null || true ;;
      esac
    fi
  done
done
for dst in Telegram/Resources/OwpenGram/art Telegram/Resources/RushGram/art; do
  [ -f "$HERE/art/icon256.ico" ] && cp "$HERE/art/icon256.ico" "$dst/icon256_debug.ico" 2>/dev/null || true
  [ -f "$HERE/art/logo_256.png" ] && cp "$HERE/art/logo_256.png" "$dst/logo_256_no_margin.png" 2>/dev/null || true
done
# RC was patched to use "..\\RushGram\\art\\..." (sed replaced OwpenGram->RushGram).
# Ensure RushGram dir has all original files too, in case names differ.
if [ -d Telegram/Resources/OwpenGram/art ] && [ -d Telegram/Resources/RushGram/art ]; then
  cp -n Telegram/Resources/OwpenGram/art/* Telegram/Resources/RushGram/art/ 2>/dev/null || true
fi

echo "== server default: 31.77.156.11:2398"
S=Telegram/SourceFiles/owpengram/owpengram_servers.cpp
python3 - "$S" <<'PY'
import re, sys, json, urllib.request
p = sys.argv[1]
src = open(p, encoding="utf-8").read()
host = "31.77.156.11"
port = 2398
src = re.sub(r'const auto kOfficialDefaultHost = u"[^"]*"_q;',
             'const auto kOfficialDefaultHost = u"%s"_q;' % host, src, count=1)
src = re.sub(r'constexpr auto kOfficialDefaultPort = \d+;',
             'constexpr auto kOfficialDefaultPort = %d;' % port, src, count=1)
try:
    info = json.load(urllib.request.urlopen(
        "http://%s:%d/owpengram/server-info" % (host, port), timeout=20))
    pem = info["rsa_public_key_pem"].strip()
    body = "".join(line + "\\n\\\n" for line in pem.splitlines()[:-1]) + pem.splitlines()[-1]
    new = 'const auto kOfficialRsaPublicKey = u"\\\n' + body + '"_q;'
    src2, n = re.subn(r'const auto kOfficialRsaPublicKey = u"\\\n.*?"_q;', lambda m: new, src, count=1, flags=re.S)
    if n == 1:
        src = src2
        print("rsa key patched")
    else:
        print("WARN: rsa key block not found")
except Exception as e:
    print("WARN: server-info fetch failed: %r" % (e,))
open(p, "w", encoding="utf-8").write(src)
print("host/port patched")
PY

echo "== updater: свой репозиторий и asset"
U=Telegram/SourceFiles/owpengram/owpengram_updater.cpp
sed -i 's|https://api.github.com/repos/owpengram/|https://api.github.com/repos/kegbii/|; s|"owpengram-desktop-client/releases/latest"|"rushgram-desktop/releases/latest"|' $U
sed -i 's|return u"OwpenGram.exe"_q;|return u"RushGram.exe"_q;|; s|return InstalledByPackage() ? u"OwpenGram.deb"_q : u"OwpenGram"_q;|return InstalledByPackage() ? QString() : u"RushGram"_q;|' $U
# теги релизов у нас v1, v1.1 -- учим апдейтер читать и их
sed -i 's|"\^\[Oo\](|\"^[OoVv](|' $U
grep -n '\[OoVv\]' $U | head -2

echo "== домены -> $DOMAIN"
# Только пользовательские строки и домены. Идентификаторы (namespace Owpengram,
# пути #include, каталог ресурсов Resources/OwpenGram) не трогаем -- иначе
# сборка рассыпается на include/branding.
python3 - "$ROOT" "$DOMAIN" <<'PY'
import os, re, sys
root, domain = sys.argv[1], sys.argv[2]

DOMAINS = [
    (r'nft\.fragment\.com',                  'nft.' + domain),
    (r'(?<![a-z0-9.-])fragment\.com',         domain),
    (r'web\.telegram\.org',                  'web.' + domain),
    (r'core\.telegram\.org',                 domain),
    (r'td\.telegram\.org',                   domain),
    (r'desktop\.telegram\.org',              domain),
    (r'ads\.telegram\.org',                  domain),
    (r'promote\.telegram\.org',              domain),
    (r'bugs\.telegram\.org',                 domain),
    (r'telegramdesktop\.github\.io',         domain),
    (r'(?<![a-z0-9.-])telegram\.org',         domain),
    (r'telegram\.me',                         domain),
    (r'(?<![a-z0-9.-])t\.me',                 domain),
    (r'(?<![:a-z0-9.-])tdesktop\.com',        domain),
    (r'(?<![a-z0-9.-])telesrv\.net',          domain),
    (r'(?<![a-z0-9.-])owpengram\.org',        domain),
    (r'(?<![a-z0-9.-])owpg://',               'rushg://'),
]
BRAND = [
    (r'OwpenGram Desktop', 'RushGram Desktop'),
    (r'OwpenGram',         'RushGram'),
    (r'Owpengram',         'Rushgram'),
]

code_exts   = ('.cpp', '.h', '.hpp', '.c', '.cc', '.mm', '.json', '.qml', '.js')
string_exts = ('.strings', '.rc', '.desktop', '.plist')
skip_dirs = ('_other', 'tests', 'test', '.git', 'lib_tl', 'ThirdParty', 'out',
             'cmake', 'lib', 'snap')
changed = 0
for dirpath, dirnames, files in os.walk(root):
    dirnames[:] = [d for d in dirnames if d not in skip_dirs]
    for name in files:
        is_code = name.endswith(code_exts)
        is_str = name.endswith(string_exts)
        if not (is_code or is_str):
            continue
        p = os.path.join(dirpath, name)
        try:
            src = open(p, encoding='utf-8', errors='strict').read()
        except (UnicodeDecodeError, OSError):
            continue
        new = src
        for pat, rep in DOMAINS:
            new = re.sub(pat, rep, new)
        if is_str:
            for pat, rep in BRAND:
                new = re.sub(pat, rep, new)
        if new != src:
            open(p, 'w', encoding='utf-8').write(new)
            changed += 1
print("files changed: %d" % changed)
if not changed:
    raise SystemExit("ERROR: домены не применены -- не найдено ни одного файла")
PY

echo "== done"
grep -n "AppName\|AppFile" Telegram/SourceFiles/core/version.h
grep -n "kOfficialDefaultHost\|kOfficialDefaultPort" Telegram/SourceFiles/owpengram/owpengram_servers.cpp | head -3
