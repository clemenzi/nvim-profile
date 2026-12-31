# nvim-profile

`nvim-profile` is a fast, zero-config Neovim configuration switcher with smart abbreviations. It runs on macOS and Linux with Bash 3.2+ and Neovim.

## Installation

```sh
curl -fsSL https://raw.githubusercontent.com/clemenzi/nvim-profile/main/bin/nvim-profile-install | sh
```

If you already have a checkout, run `./bin/nvim-profile-install` from the repository directory. The installer uses `sudo` to place `nvim-profile` in `/usr/local/bin` and shell completions in `/usr/local/share`.

Bash (with bash-completion), Zsh (with `compinit`), and Fish can complete profile names dynamically. If your shell uses custom completion paths, load the corresponding file from `completions/`.

## Profiles

Keep your Neovim configurations alongside the default `nvim` directory in `${XDG_CONFIG_HOME:-$HOME/.config}`.

```text
~/.config/
├── nvim/
├── nvim.lazyvim/
├── nvim.simple/
├── nvim.minimal/
└── nvim.minimal2/
```

Each `nvim.<name>` directory becomes a profile automatically.

## Usage

| Command | What it does |
| --- | --- |
| `nvim-profile` | Opens the default configuration. |
| `nvim-profile main.rs` | Opens a file with the default configuration. |
| `nvim-profile --lazyvim .` | Opens the `lazyvim` profile by exact name. |
| `nvim-profile -l .` | Matches `lazyvim` by prefix. |
| `nvim-profile -lv main.rs` | Matches `lazyvim` by subsequence. |
| `nvim-profile -lvim .` | Matches `lazyvim` by subsequence. |
| `nvim-profile -sm .` | Matches `simple` by subsequence. |
| `nvim-profile -m2 .` | Matches `minimal2` by subsequence. |
| `nvim-profile -- -u NONE` | Passes native flags directly to Neovim. |

Both `-` and `--` work as selector prefixes. Matching is case-sensitive and checks exact names first, then prefixes, then subsequences (characters in order, with gaps allowed). If several profiles match at the same priority, choose one from a numbered menu. Without a terminal, ambiguity is reported to stderr and exits with status 2.

Only the first argument is considered for profile matching. An unmatched argument is passed through to Neovim along with the remaining arguments. Use a leading `--` to bypass matching when a native Neovim flag could also select a profile. To pass a literal `--` to Neovim, use `nvim-profile -- --`.

A selected profile sets `NVIM_APPNAME` to `nvim.<name>`, so Neovim manages its configuration, data, state and cache directories normally. The default configuration uses Neovim's standard `nvim` directories.

## Tests

```sh
bash tests/test.sh
```

## License

[MIT](LICENSE)
