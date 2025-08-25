#!/bin/bash

SESS_FILE="$HOME/.tmux_session_list"

[ ! -f "$SESS_FILE" ] && touch "$SESS_FILE"

case_num="$1"

echo "Running sessions:"
tmux ls
echo

echo "Sessions Configured:"
echo "0) New Session"
i=1
while IFS="|" read -r sname spath; do
  [ -z "$sname" ] && continue
  echo "$i) $sname ($spath)"
  ((i++))
done <"$SESS_FILE"
echo

if [ -z "$case_num" ]; then
  read -p "Enter choice: " case_num
fi

case "$case_num" in
0)
  echo "Create new session"
  read -p "Enter new session name: " name
  read -p "Enter path: " path

  tmux new-session -ds "$name"
  tmux send-keys -t "$name:0.0" "cd $path" C-m
  tmux send-keys -t "$name:0.0" "clear" C-m
  tmux send-keys -t "$name:0.0" "nvim" C-m
  tmux split-window -v -t "$name"
  tmux send-keys -t "$name:0.1" "cd $path" C-m
  tmux send-keys -t "$name:0.1" "clear" C-m
  tmux resize-pane -D -t "$name:0.1" 18

  echo "$name|$path" >>"$SESS_FILE"

  echo "Session '$name' created at path '$path'"
  ;;
*)
  entry=$(sed -n "${case_num}p" "$SESS_FILE")
  if [ -n "$entry" ]; then
    ses_name=$(echo "$entry" | cut -d'|' -f1)
    ses_path=$(echo "$entry" | cut -d'|' -f2)

    if ! tmux has-session -t "$ses_name" 2>/dev/null; then
      echo "Re-creating session $ses_name at $ses_path"
      tmux new-session -ds "$ses_name"
      tmux send-keys -t "$ses_name:0.0" "cd $ses_path" C-m
      tmux send-keys -t "$ses_name:0.0" "clear" C-m
      tmux send-keys -t "$ses_name:0.0" "nvim" C-m
      tmux split-window -v -t "$ses_name"
      tmux send-keys -t "$ses_name:0.1" "cd $ses_path" C-m
      tmux send-keys -t "$ses_name:0.1" "clear" C-m
      tmux resize-pane -D -t "$ses_name:0.1" 18
    fi

    echo "Attaching to $ses_name"
    tmux attach -t "$ses_name"
  else
    echo "Invalid choice: $case_num"
  fi
  ;;
esac
