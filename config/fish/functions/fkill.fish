function fkill --description 'Select processes with fzf and kill them (default signal: KILL)'
    set -l signal KILL
    if set -q argv[1]
        set signal $argv[1]
    end
    set -l pids (ps -ef | sed 1d | fzf -m | awk '{print $2}')
    if test (count $pids) -gt 0
        kill -s $signal $pids
    end
end
