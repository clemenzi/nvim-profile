#!/bin/bash
set -eu

cli="$(cd "$(dirname "$0")/../bin" && pwd)/nvim-profile"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

export HOME="$tmp/home"
export XDG_CONFIG_HOME="$tmp/config with spaces"
mkdir -p "$HOME/.config/nvim.other" "$tmp/bin" "$XDG_CONFIG_HOME"/{nvim,nvim.lazyvim,nvim.simple,nvim.minimal,nvim.minimal2,nvim.later,nvim.'a*b',nvim.'a?b',nvim.'a[b',nvim.'a\b',nvim.'a b',nvim.}
touch "$XDG_CONFIG_HOME/nvim.file"
ln -s "$XDG_CONFIG_HOME/nvim.simple" "$XDG_CONFIG_HOME/nvim.link"

cat > "$tmp/bin/nvim" <<'NVIM'
#!/bin/bash
printf 'app=%s\n' "${NVIM_APPNAME-unset}"
for arg in "$@"; do
    printf 'arg=%s\n' "$arg"
done
NVIM
chmod +x "$tmp/bin/nvim"
export PATH="$tmp/bin:$PATH"

check() {
    expected=$1
    shift
    actual=$("$cli" "$@")
    if [[ "$actual" != "$expected" ]]; then
        printf 'FAIL: %s\nExpected:\n%s\nActual:\n%s\n' "$*" "$expected" "$actual" >&2
        exit 1
    fi
}

check 'app=unset'
check $'app=unset\narg=main.rs' main.rs
check $'app=nvim.lazyvim\narg=.' --lazyvim .
check $'app=nvim.minimal\narg=.' -minimal .
check $'app=nvim.lazyvim\narg=main.rs' -lv main.rs
check $'app=nvim.lazyvim\narg=.' -lvim .
check $'app=nvim.simple\narg=.' -sm .
check $'app=nvim.minimal2\narg=.' -m2 .
check $'app=nvim.link\narg=.' --link .
check $'app=nvim.later\narg=.' -lat .
check $'app=nvim.a*b\narg=.' '-*b' .
check $'app=nvim.a?b\narg=.' '-?b' .
check $'app=nvim.a[b\narg=.' '-[b' .
check $'app=nvim.a\\b\narg=.' '-\b' .
check $'app=nvim.a b\narg=.' '- b' .
check $'app=unset\narg=-file' -file
check $'app=unset\narg=-other' -other
check $'app=unset\narg=-' -
check $'app=unset\narg=-u\narg=NONE' -- -u NONE
check $'app=unset\narg=--\narg=-minimal' -- -- -minimal
check $'app=unset\narg=main.rs\narg=-simple' main.rs -simple
check $'app=nvim.lazyvim\narg=--simple\narg=with spaces\narg=\narg=*' -lv --simple 'with spaces' '' '*'
NVIM_APPNAME=nvim.other check 'app=unset'

for selector in -m -l -ab; do
    status=0
    "$cli" "$selector" </dev/null >"$tmp/out" 2>"$tmp/err" || status=$?
    [[ $status -eq 2 && ! -s "$tmp/out" ]]
    [[ $(<"$tmp/err") == *'Ambiguous selector'* ]]
done

mkdir "$XDG_CONFIG_HOME/nvim.l"
check $'app=nvim.l\narg=.' -l .
mkdir "$XDG_CONFIG_HOME/nvim.lv-other"
check $'app=nvim.lv-other\narg=.' -lv .
XDG_CONFIG_HOME='' check $'app=nvim.other\narg=.' -other .
XDG_CONFIG_HOME="$tmp/missing" check $'app=unset\narg=-other' -other
unset XDG_CONFIG_HOME
check $'app=nvim.other\narg=.' -other .

printf 'All tests passed.\n'
