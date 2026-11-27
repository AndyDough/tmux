#!/bin/bash

export FZF_DEFAULT_OPTS="--color=bg+:#3b4261,bg:-1,spinner:#7aa2f7,hl:#7aa2f7,fg:-1,header:#7aa2f7,info:#e0af68,pointer:#7aa2f7,marker:#e0af68,fg+:-1,prompt:#7aa2f7,hl+:#7aa2f7,border:#3b4261"

SEARCH_DIRS=(
    "$HOME/projects"
)

find_projects() {
    for dir in "${SEARCH_DIRS[@]}"; do
        if [ -d "$dir" ]; then
            find "$dir" -mindepth 1 -maxdepth 1 -type d
        fi
    done
}

selected=$(find_projects | fzf --height 40% --reverse --preview 'ls -la {}')

if [ -z "$selected" ]; then
    exit 0
fi

session_name=$(basename "$selected" | tr . _)

if ! tmux has-session -t "$session_name" 2>/dev/null; then
    tmux new-session -d -s "$session_name" -c "$selected" -n "nvim"
    tmux send-keys -t "$session_name:1" "nvim" Enter

    tmux new-window -t "$session_name" -c "$selected" -n "build"

    tmux new-window -t "$session_name" -c "$selected" -n "shell"

    tmux select-window -t "$session_name:1"
fi

if [ -z "$TMUX" ]; then
    tmux attach-session -t "$session_name"
else
    tmux switch-client -t "$session_name"
fi
