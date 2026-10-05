# Pick a project directory with fzf and switch to (or create) a tmux session for it.
# Usage: tmux-sessionizer [dir]
# Search roots can be overridden with TMUX_SESSIONIZER_PATHS (space separated).

if [[ $# -eq 1 ]]; then
  selected=$1
else
  read -r -a roots <<<"${TMUX_SESSIONIZER_PATHS:-$HOME/workspace $HOME/nix-config $HOME/Documents $HOME/Desktop}"
  existing=()
  for root in "${roots[@]}"; do
    [[ -d $root ]] && existing+=("$root")
  done
  selected=$(fd --type d --min-depth 1 --max-depth 2 . "${existing[@]}" 2>/dev/null | fzf --prompt "project> ") || true
fi

if [[ -z ${selected:-} ]]; then
  exit 0
fi

selected=${selected%/}
selected_name=$(basename "$selected" | tr . _)

if [[ -z ${TMUX:-} ]] && ! pgrep -x tmux >/dev/null; then
  exec tmux new-session -s "$selected_name" -c "$selected"
fi

if ! tmux has-session -t="$selected_name" 2>/dev/null; then
  tmux new-session -ds "$selected_name" -c "$selected"
fi

if [[ -z ${TMUX:-} ]]; then
  exec tmux attach-session -t "$selected_name"
else
  tmux switch-client -t "$selected_name"
fi
