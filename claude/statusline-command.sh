#!/bin/bash
# Claude Code status line: cost, burn rate, model+effort, context %, tokens, wall/api time
input=$(cat)

j() { echo "$input" | jq -r "$1 // empty"; }

model=$(j '.model.display_name')
effort=$(j '.effort.level')
cost=$(j '.cost.total_cost_usd')
wall_ms=$(j '.cost.total_duration_ms')
api_ms=$(j '.cost.total_api_duration_ms')
used=$(j '.context_window.used_percentage')
tin=$(j '.context_window.total_input_tokens')
tout=$(j '.context_window.total_output_tokens')

RST=$'\033[0m'; DIM=$'\033[2m'
GRN=$'\033[32m'; YEL=$'\033[33m'; RED=$'\033[31m'
CYN=$'\033[36m'; MAG=$'\033[35m'

fmt_tok() {
  awk -v n="${1:-0}" 'BEGIN{ if(n>=1000000) printf "%.1fM", n/1000000; else if(n>=1000) printf "%.1fk", n/1000; else printf "%d", n }'
}
fmt_dur() {
  local s=$(( ${1:-0} / 1000 ))
  local h=$((s/3600)) m=$(((s%3600)/60)) sec=$((s%60))
  if [ $h -gt 0 ]; then printf '%dh%02dm' $h $m
  elif [ $m -gt 0 ]; then printf '%dm%02ds' $m $sec
  else printf '%ds' $sec; fi
}

parts=()

# Cost and burn rate
if [ -n "$cost" ]; then
  c=$(printf '$%.2f' "$cost")
  if [ -n "$wall_ms" ] && [ "$wall_ms" -gt 60000 ] 2>/dev/null; then
    rate=$(awk -v c="$cost" -v ms="$wall_ms" 'BEGIN{printf "%.2f", c/(ms/3600000)}')
    parts+=("${YEL}${c}${RST} ${DIM}(\$${rate}/hr)${RST}")
  else
    parts+=("${YEL}${c}${RST} ${DIM}(\$--/hr)${RST}")
  fi
fi

# Model with effort
if [ -n "$model" ]; then
  m="${CYN}${model}${RST}"
  [ -n "$effort" ] && m="$m ${DIM}[${effort}]${RST}"
  parts+=("$m")
fi

# Context used, color coded
if [ -n "$used" ]; then
  p=$(printf '%.0f' "$used")
  if [ "$p" -ge 80 ]; then col=$RED; elif [ "$p" -ge 50 ]; then col=$YEL; else col=$GRN; fi
  parts+=("ctx ${col}${p}%${RST}")
fi

# Tokens
if [ -n "$tin" ] || [ -n "$tout" ]; then
  parts+=("${MAG}in $(fmt_tok "$tin") / out $(fmt_tok "$tout")${RST}")
fi

# Times
[ -n "$wall_ms" ] && parts+=("wall $(fmt_dur "$wall_ms")")
[ -n "$api_ms" ] && parts+=("api $(fmt_dur "$api_ms")")

out=""
for p in "${parts[@]}"; do
  [ -n "$out" ] && out="$out ${DIM}|${RST} "
  out="$out$p"
done
printf '%s\n' "$out"
