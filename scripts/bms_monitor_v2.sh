#!/bin/bash
# Monitor BookMyShow using Browserless unblock API

BROWSERLESS_URL="https://browserless.flo8.space"
API_TOKEN="32Au56R3YWkU4TmTQH4hzCCDCpknfSnc"
BMS_URL="https://in.bookmyshow.com/sports/super-8-match-12-icc-men-s-t20-wc-2026/ET00474002"
LOG_FILE="/root/.openclaw/workspace/scripts/bms_monitor.log"
STATUS_FILE="/root/.openclaw/workspace/scripts/bms_status.txt"

echo "Checking BookMyShow at $(date '+%Y-%m-%d %H:%M:%S IST')..." >> "$LOG_FILE"

# Try using Browserless scrape API
RESPONSE=$(curl -s -X POST "${BROWSERLESS_URL}/scrape?token=${API_TOKEN}" \
  -H "Content-Type: application/json" \
  --max-time 45 \
  -d "{
    \"url\": \"${BMS_URL}\",
    \"elements\": [
      {
        \"selector\": \"body\"
      }
    ],
    \"waitFor\": 5000,
    \"gotoOptions\": {
      \"waitUntil\": \"networkidle2\",
      \"timeout\": 30000
    }
  }")

# Check if we got a valid response
if echo "$RESPONSE" | grep -q '"data"'; then
  # Extract text content
  PAGE_CONTENT=$(echo "$RESPONSE" | grep -o '"text":"[^"]*"' | head -1 | sed 's/"text":"//g' | sed 's/\\n/ /g' | sed 's/\\t/ /g')
  
  if [ -z "$PAGE_CONTENT" ]; then
    echo "$(date '+%Y-%m-%d %H:%M:%S IST'): Got JSON but no text content' >> "$LOG_FILE"
    echo "UNKNOWN"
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
    echo "$(date '+%Y-%m-%d %H:%M:%S IST'): Status: Unknown (content below)" >> "$LOG_FILE"
    echo "$PAGE_CONTENT" >> "$LOG_FILE"
  fi
else
  echo "$(date '+%Y-%m-%d %H:%M:%S IST'): Browserless request failed' >> "$LOG_FILE"
  echo "FAILED"
  echo "$RESPONSE" >> "$LOG_FILE"
  exit 1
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
