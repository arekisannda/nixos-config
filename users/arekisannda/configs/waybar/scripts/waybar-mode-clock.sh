MODE="$(swaymsg -t get_binding_state | jq -r '.name')"
TOOLTIP=""

if [ "$MODE" = "default" ]; then
    TEXT="$(date +"%a %b %d %Y %I:%M %p")"
else
    TEXT_FILE="/tmp/mode_${MODE}_text"
    HELP_FILE="/tmp/mode_${MODE}_help"

    # Fall back to the mode name if there is no text file
    if [ -e "$TEXT_FILE" ]; then
        TEXT="$(cat "$TEXT_FILE")"
    else
        TEXT="$MODE"
    fi

    if [ -e "$HELP_FILE" ]; then
        TOOLTIP="$(cat "$HELP_FILE")"
    fi
fi

# -c keeps the JSON on one line, which Waybar needs
jq -cn --arg text "$TEXT" --arg tooltip "$TOOLTIP" \
    '{text: $text, tooltip: $tooltip}'
