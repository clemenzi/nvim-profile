_nvim_profile() {
    COMPREPLY=()
    [[ $COMP_CWORD -eq 1 ]] || return

    local current=${COMP_WORDS[COMP_CWORD]} prefix=-- dir candidate
    case "$current" in
        --*) ;;
        -*) prefix=- ;;
        '') ;;
        *) return ;;
    esac

    for dir in "${XDG_CONFIG_HOME:-$HOME/.config}"/nvim.*; do
        [[ -d "$dir" && "${dir##*/}" != nvim. ]] || continue
        candidate="$prefix${dir##*/nvim.}"
        [[ "$candidate" == "$current"* ]] && COMPREPLY+=("$candidate")
    done
}

complete -o default -F _nvim_profile nvim-profile
