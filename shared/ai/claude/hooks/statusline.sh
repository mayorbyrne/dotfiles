#!/usr/bin/env bash

esc=$'\033'
reset="${esc}[0m"
dim="${esc}[2m"

# Unit separator, not tab: read collapses empty fields on whitespace separators.
IFS=$'\037' read -r dir model effort ctx < <(
    jq -r '[
        .workspace.current_dir // "",
        .model.display_name // "",
        .effort.level // "",
        (.context_window.used_percentage | if . == null then "" else (. + 0.5 | floor) end)
    ] | join("\u001f")' 2>/dev/null
)

dir="${dir:-$PWD}"
parts=("${esc}[36m${dir##*/}${reset}")

branch="$(git -C "$dir" branch --show-current 2>/dev/null)"
if [ -n "$branch" ]; then
    parts+=("${esc}[35m${branch}${reset}")
fi

if [ -n "$model" ]; then
    segment="${dim}${model}${reset}"
    if [ -n "$effort" ]; then
        segment+=" ${esc}[38;5;208m[${effort}]${reset}"
    fi
    parts+=("$segment")
fi

if [ -n "$ctx" ]; then
    if [ "$ctx" -ge 80 ]; then
        color=196
    elif [ "$ctx" -ge 50 ]; then
        color=226
    else
        color=82
    fi
    parts+=("${esc}[38;5;${color}m[CTX:${ctx}%]${reset}")
fi

out="${parts[0]}"
for part in "${parts[@]:1}"; do
    out+=" ${dim}|${reset} ${part}"
done
printf '%s' "$out"
