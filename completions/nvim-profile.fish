function __nvim_profile_candidates
    set -l current (commandline -ct)
    set -l prefix --
    switch "$current"
        case '--*' ''
        case '-*'
            set prefix -
        case '*'
            return
    end

    set -l config $XDG_CONFIG_HOME
    if test -z "$config"
        set config $HOME/.config
    end

    for dir in "$config"/nvim.*
        test -d "$dir"; or continue
        set -l profile (string replace -r '^.*/nvim\.' '' -- "$dir")
        test -n "$profile"; or continue
        printf '%s%s\n' "$prefix" "$profile"
    end
end

complete -c nvim-profile -n 'test (count (commandline -opc)) -eq 1' -a '(__nvim_profile_candidates)'
