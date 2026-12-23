#!/usr/bin/env bash

ACTION="$1"

case "$ACTION" in
prev)
  playerctl previous
  ;;
toggle)
  playerctl play-pause
  ;;
next)
  playerctl next
  ;;
status)
  if ! playerctl status >/dev/null 2>&1; then
    echo '{"text":"No music playing","tooltip":"No active music player"}'
    exit 0
  fi

  STATUS=$(playerctl status)
  TITLE=$(playerctl metadata --format '{{artist}} — {{title}}' 2>/dev/null)

  if [[ "$STATUS" == "Playing" ]]; then
    ICON="󰏤 "
  else
    ICON="󰐊 "
  fi

  jq -cn \
    --arg text "$ICON" \
    --arg tooltip "$TITLE" \
    '{text:$text, tooltip:$tooltip}'
  ;;

title)
  WIDTH=35
  DELAY=0.2
  LAST_TITLE=""
  LAST_TEXT=""
  OFFSET=0

  while true; do
    TITLE=$(playerctl metadata --format '{{artist}} — {{title}}' 2>/dev/null)

    if [[ -z "$TITLE" ]]; then
      TITLE="Nothing playing"
    fi

    if [[ "$TITLE" != "$LAST_TITLE" ]]; then
      OFFSET=0
      LAST_TITLE="$TITLE"
    fi

    CURSOR=$(hyprctl cursorpos 2>/dev/null)
    IFS=', ' read -r CURSOR_X CURSOR_Y <<<"$CURSOR"

    if [[ "$CURSOR_X" =~ ^[0-9]+$ && "$CURSOR_Y" =~ ^[0-9]+$ ]] &&
      ((CURSOR_X >= 2301 && CURSOR_X <= 2613 &&
      CURSOR_Y >= 170 && CURSOR_Y <= 198)); then

      if ((${#TITLE} > WIDTH)); then
        SCROLL="${TITLE}     ${TITLE}"
        DISPLAY="${SCROLL:OFFSET:WIDTH}"
        OFFSET=$(((OFFSET + 1) % (${#TITLE} + 5)))
      else
        DISPLAY="$TITLE"
      fi
    else
      DISPLAY="$TITLE"
      OFFSET=0
    fi

    if [[ "$DISPLAY" != "$LAST_TEXT" ]]; then
      DISPLAY=${DISPLAY//&/\&amp;}
      DISPLAY=${DISPLAY//</\&lt;}
      DISPLAY=${DISPLAY//>/\&gt;}
      DISPLAY=${DISPLAY//\"/\&quot;}
      DISPLAY=${DISPLAY//\'/\&apos;}

      jq -cn --arg text "$DISPLAY" \
        --arg tooltip "$TITLE" \
        '{text:$text, tooltip:$tooltip}'

      LAST_TEXT="$DISPLAY"
    fi

    sleep "$DELAY"
  done
  ;;

*)
  echo "Usage: $0 {prev|toggle|next|status|title}"
  exit 1
  ;;
esac
