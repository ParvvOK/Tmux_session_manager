#!/usr/bin/env bash

RED=$'\033[38;5;196m'
LIME=$'\033[38;5;118m'
PINK=$'\033[38;5;205m'
BOLD=$'\033[1m'
BRIGHT_BLUE=$'\033[38;5;81m'
RESET=$'\033[0m'

if [ "$#" -ne 2 ]; then
  printf 'Usage: %s <file1> <file2>\n' "$0" >&2
  exit 1
fi

file1=$1
file2=$2

if [ ! -f "$file1" ]; then
  printf "Error: '%s' not found.\n" "$file1" >&2
  exit 1
fi
if [ ! -f "$file2" ]; then
  printf "Error: '%s' not found.\n" "$file2" >&2
  exit 1
fi

term_width=$(tput cols 2>/dev/null || echo 150)
if [ "$term_width" -lt 40 ]; then term_width=150; fi

half=$(( (term_width - 3) / 2 ))

{
  printf "%b%-*s%b | %b%-*s%b\n" \
    "$BOLD$BRIGHT_BLUE" "$half" "$file1" "$RESET" \
    "$BOLD$BRIGHT_BLUE" "$half" "$file2" "$RESET"
  printf '%*s\n' "$term_width" '' | tr ' ' '-'

  diff --side-by-side --width="$term_width" --expand-tabs --text "$file1" "$file2" |
  while IFS= read -r line; do
    marker=""
    sep_col=$(( (term_width - 1) / 2 ))
    if [ "${#line}" -gt "$sep_col" ]; then
      marker="${line:$sep_col:1}"
    fi

    case "$marker" in
      '|') printf "%b%s%b\n" "$PINK" "$line" "$RESET" ;;
      '<') printf "%b%s%b\n" "$RED" "$line" "$RESET" ;;
      '>') printf "%b%s%b\n" "$LIME" "$line" "$RESET" ;;
      *)   printf "%s\n" "$line" ;;
    esac
  done
} | less -R
