#!/usr/bin/env bash
# Kontrola repozitáře bez podpisového klíče a bez sítě (běží na pull requestech, jde spustit i lokálně):
#   - skripty ve scripts/ projdou `bash -n` a shellcheck (od úrovně warning; poznámky info/style se liší verzí)
#   - apps.txt má platné řádky a žádnou aplikaci ani balíček dvakrát
#   - každá aplikace má keys/<balíček>.asc a keys/<balíček>.fingerprint a otisk patří tomu klíči
#   - keys/fingerprint patří klíči keys/icenux.asc
#   - v keys/ nezůstal klíč aplikace, která v apps.txt není
# Vypíše všechny nálezy a skončí chybou, když nějaký je. Celý build (scripts/build-site.sh) nespouští.
#
# Volání: scripts/check.sh
# Potřebuje bash, gpg a shellcheck.
set -euo pipefail
cd "$(dirname "$0")/.."

fails=0
fail() { echo "check: $*" >&2; fails=$((fails + 1)); }

# otisk primárního klíče v souboru (prázdný, když soubor není jeden veřejný klíč)
key_fpr() {
    gpg --batch --show-keys --with-colons "$1" 2>/dev/null | awk -F: '
        $1 == "pub" { pubs++; want = 1 }
        $1 == "fpr" && want { fpr = $10; want = 0 }
        END { if (pubs == 1) print fpr }'
}

# otisk v souboru .fingerprint musí být 40 hexadecimálních znaků a patřit klíči
check_key() {
    local key=$1 fprfile=$2 want got
    [ -f "$key" ] || { fail "chybí $key"; return; }
    [ -f "$fprfile" ] || { fail "chybí $fprfile"; return; }
    want=$(tr -d '[:space:]' < "$fprfile")
    [[ $want =~ ^[0-9A-F]{40}$ ]] || { fail "$fprfile: otisk není 40 velkých hexadecimálních znaků"; return; }
    got=$(key_fpr "$key")
    [ -n "$got" ] || { fail "$key: soubor neobsahuje právě jeden veřejný klíč"; return; }
    [ "$got" = "$want" ] || fail "$fprfile: otisk $want neodpovídá klíči $key ($got)"
}

command -v shellcheck > /dev/null || fail "chybí shellcheck"
for f in scripts/*.sh; do
    bash -n "$f" || fail "$f: chyba syntaxe"
    if command -v shellcheck > /dev/null; then
        shellcheck -s bash -S warning "$f" || fail "$f: shellcheck hlásí nálezy"
    fi
done

names=()
declare -A seen_app=() seen_name=()
while read -r app pkg rest; do
    case "$app" in ''|'#'*) continue ;; esac
    name=${pkg:-${app##*/}}
    [ -z "$rest" ] || fail "apps.txt: '$app' má víc než dva sloupce"
    [[ $app =~ ^[A-Za-z0-9][A-Za-z0-9._-]*/[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || fail "apps.txt: '$app' není vlastník/repozitář"
    [[ $name =~ ^[A-Za-z0-9][A-Za-z0-9._+-]*$ ]] || { fail "apps.txt: nepovolené jméno balíčku '$name'"; continue; }
    [ -z "${seen_app[$app]:-}" ] || fail "apps.txt: '$app' je uvedený dvakrát"
    [ -z "${seen_name[$name]:-}" ] || fail "apps.txt: balíček '$name' je uvedený dvakrát"
    seen_app[$app]=1
    seen_name[$name]=1
    names+=("$name")
    check_key "keys/$name.asc" "keys/$name.fingerprint"
done < apps.txt
[ "${#names[@]}" -gt 0 ] || fail "apps.txt je prázdný"

check_key keys/icenux.asc keys/fingerprint

for f in keys/*.asc keys/*.fingerprint; do
    base=${f##*/}
    name=${base%.*}
    [ "$base" = icenux.asc ] && continue
    [ -n "${seen_name[$name]:-}" ] || fail "$f: aplikace '$name' není v apps.txt"
done

if [ "$fails" -gt 0 ]; then
    echo "check: nálezů: $fails" >&2
    exit 1
fi
echo "check: v pořádku (${#names[@]} aplikací, $(find scripts -name '*.sh' | wc -l) skripty)"
