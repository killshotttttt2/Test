#!/bin/bash
# Monitor BookMyShow page for booking availability

URL="https://in.bookmyshow.com/sports/super-8-match-12-icc-men-s-t20-wc-2026/ET00474002"
LOG_FILE="/root/.openclaw/workspace/scripts/bms_monitor.log"
STATUS_FILE="/root/.openclaw/workspace/scripts/bms_status.txt"

# Current timestamp
echo "Checking BookMyShow status at $(date '+%Y-%m-%d %H:%M:%S IST')..." >> "$LOG_FILE"

# Try to fetch page with various user agents
CONTENT=$(curl -s -L -A "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36" \
  -H "Accept: text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8" \
  --max-time 10 "$URL" 2>/dev/null)

if [ -z "$CONTENT" ]; then
    echo "Failed to fetch (Cloudflare blocked)" >> "$LOG_FILE"
    echo "FAILED"
    exit 1
fi

# Check for status indicators
if echo "$CONTENT" | grep -iq "coming soon"; then
    CURRENT_STATUS="COMING_SOON"
    echo "Status: Coming Soon" >> "$LOG_FILE"
elif echo "$CONTENT" | grep -iq "book\|buy\|register\|tickets"; then
    CURRENT_STATUS="BOOKABLE"
    echo "Status: BOOKABLE - ALERT!" >> "$LOG_FILE"
elif echo "$CONTENT" | grep -iq "sold out"; then
    CURRENT_STATUS="SOLD_OUT"
    echo "Status: Sold Out" >> "$LOG_FILE"
else
    CURRENT_STATUS="UNKNOWN"
    echo "Status: Unknown" >> "$LOG_FILE"
fi

# Check if status changed from previous
if [ -f "$STATUS_FILE" ]; then
    PREV_STATUS=$(cat "$STATUS_FILE")
    echo "Previous: $PREV_STATUS, Current: $CURRENT_STATUS" >> "$LOG_FILE"

    if [ "$PREV_STATUS" = "COMING_SOON" ] && [ "$CURRENT_STATUS" = "BOOKABLE" ]; then
        # Status changed from coming soon to bookable - ALERT!
        echo "*** STATUS CHANGED TO BOOKABLE ***" >> "$LOG_FILE"
        echo "BOOKABLE_ALERT"  # This will trigger alert
    fi
fi

# Save current status
echo "$CURRENT_STATUS" > "$STATUS_FILE"

# Output current status
echo "$CURRENT_STATUS"
