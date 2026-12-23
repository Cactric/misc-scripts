#!/usr/bin/zsh

colour() {
    dangerInterval=604800 # 7 days
    warningInterval=259200 # 3 days
    neutralInterval=3600 # 1 hour
    # less than 1 hour has a green "good" colour
    
    # return if the user doesn't want colours
    if printenv NO_COLOR > /dev/null; then
        printf %s "${1}"
        return
    fi
    
    ts=$(date -d "${1}" +%s)
    if [ -z "$ts" ]; then
        return
    fi
    
    now=$(date +%s)
    delta=$(( "$ts" - "$now" ))
    if   [ "$delta" -lt -$dangerInterval ]; then
        printf "\e[1;31m$%s\e[0m" "${1}" # bold + red
    elif [ "$delta" -lt -$warningInterval ]; then
        printf "\e[1;33m%s\e[0m" "${1}" # bold + yellow
    elif [ "$delta" -lt -$neutralInterval ]; then
        printf "\e[0m%s\e[0m" "${1}" # normal text
    else # greater* than neutralInterval
        printf "\e[32m%s\e[0m" "${1}" # green
    fi
}

lastUpd="$(date '+%a %e %b %Y %H:%M:%S' -r /var/log/pacman.log)"
printf "Last update: %s\n" "$(colour "$lastUpd")"

STATE="${XDG_STATE_HOME:-$HOME/.local/state}"
# shellcheck disable=SC2012
backupHost="$(ls --sort=time --reverse "$STATE"/last-btl-*-finished | head -n 1)"
lastBtl="$(< "${backupHost}")"
printf "Last backup: %s\n" "$(colour "$lastBtl")"

now="$(date '+%a %e %b %Y %H:%M:%S')"
printf "Now:         %s\n" "$now"
