#!/usr/bin/env bash

# battery configuration
BATTERY_PATH="/sys/class/power_supply"
LOW_BATTERY="${LOW_BATTERY:-10}"
CHECK_INTERVAL="${CHECK_INTERVAL:-30}"

low_notified=false
BATTERY_CAPACITY=""
BATTERY_STATUS=""
BATTERY_DEVICE=""

# read battery information
read_battery() {
    local battery
    local battery_type
    local capacity
    local status

    for battery in "$BATTERY_PATH"/*; do
        [[ -e "$battery" ]] || continue

        [[ -r "$battery/capacity" ]] || continue
        [[ -r "$battery/status" ]] || continue

        if [[ -r "$battery/type" ]]; then
            battery_type=$(<"$battery/type")
            [[ "$battery_type" == "Battery" ]] || continue
        else
            [[ "$(basename "$battery")" == BAT* ]] || continue
        fi

        capacity=$(<"$battery/capacity")
        status=$(<"$battery/status")

        [[ "$capacity" =~ ^[0-9]+$ ]] || continue

        BATTERY_DEVICE=$(basename "$battery")
        BATTERY_CAPACITY=$capacity
        BATTERY_STATUS=$status

        return 0
    done

    return 1
}

# check battery level
check_battery() {
    if ! read_battery; then
        echo "[Battery Manager] No battery found."
        return
    fi

    echo "[Battery Manager] $BATTERY_DEVICE: ${BATTERY_CAPACITY}% - $BATTERY_STATUS"

    # notify when battery is low
    if [[ "$BATTERY_CAPACITY" -le "$LOW_BATTERY" && "$BATTERY_STATUS" == "Discharging" ]]; then
    
        if [[ "$low_notified" == false ]]; then
            if notify-send \
                --app-name="Battery Manager" \
                --urgency=critical \
                --expire-time=0 \
                "Battery running low" \
                "Your battery is at ${BATTERY_CAPACITY}%. Please connect your charger."
            then
                low_notified=true
                echo "[Battery Manager] Critical battery notification sent."
            else
                echo "[Battery Manager] Failed to send notification."
            fi
        fi
    
    # reset notification when charging or battery recovers
    else
        low_notified=false
    fi
}

# check notification command
if ! command -v notify-send >/dev/null 2>&1; then
    echo "[Battery Manager] notify-send is not installed."
    exit 1
fi

# battery monitoring loop
while true; do
    check_battery
    sleep "$CHECK_INTERVAL"
done
