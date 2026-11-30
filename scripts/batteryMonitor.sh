#!/usr/bin/env bash

# battery configuration
BATTERY_PATH="/sys/class/power_supply"
LOW_BATTERY=15
low_notified=false

# check battery level
check_battery() {
    local battery
    local capacity
    local status

    battery=$(find "$BATTERY_PATH" -maxdepth 1 -type d -name 'BAT*' | head -n 1)

    if [[ -z "$battery" ]]; then
        return
    fi

    capacity=$(cat "$battery/capacity")
    status=$(cat "$battery/status")

    # notify when battery is low
    if [[ "$capacity" -le "$LOW_BATTERY" && "$status" == "Discharging" ]]; then
        if [[ "$low_notified" == false ]]; then
            notify-send \
                --app-name="Battery Manager" \
                --urgency=low \
                "Battery running low" \
                "Your battery is at ${capacity}%. Please connect your charger."

            low_notified=true
        fi

    # reset notification when charging or battery recovers
    elif [[ "$status" != "Discharging" || "$capacity" -gt "$LOW_BATTERY" ]]; then
        low_notified=false
    fi
}

# battery monitoring loop
while true; do
    check_battery
    sleep 30
done
