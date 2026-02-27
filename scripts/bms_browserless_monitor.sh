#!/bin/bash
# Monitor BookMyShow using Browserless for booking availability

BROWSERLESS_URL="https://browserless.flo8.space"
API_TOKEN="32Au56R3YWkU4TmTQH4hzCCDCpknfSnc"
BMS_URL="https://in.bookmyshow.com/sports/super-8-match-12-icc-men-s-t20-wc-2026/ET00474002"
LOG_FILE="/root/.openclaw/workspace/scripts/bms_browserless_monitor.log"
STATUS_FILE="/root/.openclaw/workspace/scripts/bms_status.txt"

echo "Checking BookMyShow at $(date '+%Y-%m-%d %H:%M:%S IST')..." >> "$LOG_FILE"

# Use Browserless scrape API to fetch page
RESPONSE=$(curl -s -X POST "${BROWSERLESS_URL}/scrape?token=${API_TOKEN}" \
  -H "Content-Type: application/json" \
  -d "{
    \"url\": \"${BMS_URL}\",
    \"elements\": [
      {
        \"selector\": \"body\"
      }
    ]
  }" \
  --max-time 30)

if [ -z "$RESPONSE" ]; then
    echo "$(date '+%Y-%m-%d %H:%M:%S IST'): Failed to fetch via Browserless' >> "$LOG_FILE"
    echo "FAILED"
    exit 1
fi

# Extract the text content from the JSON response
PAGE_CONTENT=$(echo "$RESPONSE" | grep -o '"text":"[^"]*"' | sed 's/"text":"//g' | head -1 | sed 's/\\n/ /g' | sed 's/\\t/ /g')

if [ -z "$PAGE_CONTENT" ]; then
    echo "$(date '+%Y-%m-%d %H:%M:%S IST'): No content extracted' >> "$LOG_FILE"
    echo "FAILED"
    exit 1
fi

# Check for status indicators
if echo "$PAGE_CONTENT" | grep -iq "coming soon"; then
    CURRENT_STATUS="COMING_SOON"
    echo "$(date '+%Y-%m-%d %H:%M:%S IST'): Status: Coming Soon' >> "$LOG_FILE"
elif echo "$PAGE_CONTENT" | grep -iq "book\|buy\|register\|tickets\|book now"; then
    CURRENT_STATUS="BOOKABLE"
    echo "$(date '+%Y-%m-%d %H:%M:%S IST'): Status: BOOKABLE - ALERT!' >> "$LOG_FILE"
elif echo "$PAGE_CONTENT" | grep -iq "sold out"; then
    CURRENT_STATUS="SOLD_OUT"
    echo "$(date '+%Y-%m-%d %H:%M:%S IST'): Status: Sold Out' >> "$LOG_FILE"
else
    CURRENT_STATUS="UNKNOWN"
    echo "$(date '+%Y-%m-%d %H:%M:%S IST'): Status: Unknown' >> "$LOG_FILE"
    echo "Content snippet: $(echo "$PAGE_CONTENT" | head -c 200)" >> "$LOG_FILE"
fi

# Check if status changed from previous
if [ -f "$STATUS_FILE" ]; then
    PREV_STATUS=$(cat "$STATUS_FILE")
    echo "Previous: $PREV_STATUS, Current: $CURRENT_STATUS" >> "$LOG_FILE"

    if [ "$PREV_STATUS" = "COMING_SOON" ] && [ "$CURRENT_STATUS" = "BOOKABLE" ]; then
        # Status changed from coming soon to bookable - ALERT!
        echo "*** STATUS CHANGED TO BOOKABLE ***" >> "$LOG_FILE"
        echo "BOOKABLE_ALERT"
    fi
fi

# Save current status
echo "$CURRENT_STATUS" > "$STATUS_FILE"

# Output current status
echo "$CURRENT_STATUS"
