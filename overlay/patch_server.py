#!/usr/bin/env python3
"""Переключает tdesktop с серверов Telegram на self-hosted RushGram.

Правит Telegram/SourceFiles/mtproto/mtproto_dc_options.cpp:
  * kBuiltInDcs / kBuiltInDcsIPv6 — адреса DC
  * kPublicRSAKeys — публичный ключ сервера
"""
import re
import sys
import urllib.request
import json

HOST = sys.argv[1] if len(sys.argv) > 1 else "31.77.156.11"
PORT = int(sys.argv[2]) if len(sys.argv) > 2 else 2398
ROOT = sys.argv[3] if len(sys.argv) > 3 else "."

info = json.load(urllib.request.urlopen(f"http://{HOST}:{PORT}/owpengram/server-info", timeout=15))
key = info["rsa_public_key_pem"].strip()
dc_id = int(info.get("dc_id") or 2)

path = f"{ROOT}/Telegram/SourceFiles/mtproto/mtproto_dc_options.cpp"
src = open(path, encoding="utf-8").read()

# --- адреса DC: все указывают на один self-hosted сервер ---
entries = "\n".join(
    '\t{ %d, "%s", %d },' % (i, HOST, PORT) for i in range(1, 6)
)
new_dcs = "const BuiltInDc kBuiltInDcs[] = {\n" + entries + "\n};"
src = re.sub(r"const BuiltInDc kBuiltInDcs\[\] = \{.*?\n\};", lambda m: new_dcs, src, count=1, flags=re.S)

new_dcs6 = 'const BuiltInDc kBuiltInDcsIPv6[] = {\n\t{ %d, "%s", %d }\n};' % (dc_id, HOST, PORT)
src = re.sub(r"const BuiltInDc kBuiltInDcsIPv6\[\] = \{.*?\n\};", lambda m: new_dcs6, src, count=1, flags=re.S)

# --- публичный ключ сервера ---
text = 'const char *kPublicRSAKeys[] = { "\\\n' + "\\n\\\n".join(key.splitlines()) + '" };'
new_keys = text
src = re.sub(r'const char \*kPublicRSAKeys\[\] = \{.*?\};', lambda m: new_keys, src, count=1, flags=re.S)

open(path, "w", encoding="utf-8").write(src)
print(f"patched {path}: dc={dc_id} -> {HOST}:{PORT}, key={key.splitlines()[1][:20]}…")
