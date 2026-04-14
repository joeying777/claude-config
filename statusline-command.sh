#!/bin/sh
# Claude Code status line — visual progress bars
input=$(cat)

# Render a progress bar: make_bar <percentage_float> <width>
# Outputs something like: [████████░░░░░░░░░░░░] 40%
make_bar() {
  pct="$1"
  width="$2"
  filled=$(echo "$pct $width" | awk '{f=int($1/100*$2+0.5); if(f>$2) f=$2; print f}')
  empty=$(( width - filled ))
  bar=""
  i=0
  while [ "$i" -lt "$filled" ]; do
    bar="${bar}█"
    i=$(( i + 1 ))
  done
  i=0
  while [ "$i" -lt "$empty" ]; do
    bar="${bar}░"
    i=$(( i + 1 ))
  done
  label=$(printf '%.0f' "$pct")
  printf '[%s] %3s%%' "$bar" "$label"
}

# Context window usage
used_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')

# Rate limits
five_pct=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
week_pct=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')

BAR_WIDTH=20
output=""

# Context bar
if [ -n "$used_pct" ]; then
  ctx_bar=$(make_bar "$used_pct" "$BAR_WIDTH")
  output="ctx  ${ctx_bar}"
fi

# 5-hour rate limit bar
if [ -n "$five_pct" ]; then
  five_bar=$(make_bar "$five_pct" "$BAR_WIDTH")
  if [ -n "$output" ]; then
    output="${output}  |  5h ${five_bar}"
  else
    output="5h ${five_bar}"
  fi
fi

# 7-day rate limit bar
if [ -n "$week_pct" ]; then
  week_bar=$(make_bar "$week_pct" "$BAR_WIDTH")
  if [ -n "$output" ]; then
    output="${output}  |  7d ${week_bar}"
  else
    output="7d ${week_bar}"
  fi
fi

printf '%s' "$output"
