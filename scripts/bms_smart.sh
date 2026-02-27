#!/bin/bash
# Monitor BookMyShow using Browserless scrape API

BROWSERLESS_URL="https://browserless.flo8.space"
API_TOKEN="32Au56R3YWkU4TmTQH4hzCCDCpknfSnc"
BMS_URL="https://in.bookmyshow.com/sports/super-8-match-12-icc-men-s-t20-wc-2026/ET00474002"
LOG_FILE="/root/.openclaw/workspace/scripts/bms_monitor.log"
STATUS_FILE="/root/.openclaw/workspace/scripts/bms_status.txt"

echo "Checking BookMyShow at $(date +%Y-%m-%d) $(date +%H:%M:%S) IST..." >> "$LOG_FILE"

# Try scraping multiple elements that might contain booking status
RESPONSE=$(curl -s -X POST "${BROWSERLESS_URL}/scrape?token=${API_TOKEN}" \
  -H "Content-Type: application/json" \
  --max-time 45 \
  -d "{\"url\":\"${BMS_URL}\",\"elements\":[{\"selector\":\"body\"},{\"selector\":\".status\"},{\"selector\":\".booking-status\"},{\"selector\":\".book-button\"},{\"selector\":\"[data-testid*='book'\"]}]}")

if echo "$RESPONSE" | grep -q '"data"'; then
  # Extract all text from results
  PAGE_TEXT=$(echo "$RESPONSE" | grep -o '"text":"[^"]*"' | sed 's/"text":"//g' | tr '\n' ' ')
  
  if [ -z "$PAGE_TEXT" ]; then
    echo "$(date +%Y-%m-%d) $(date +%H:%M:%S) IST: No text extracted" >> "$LOG_FILE"
    echo "UNKNOWN"
    exit 1
  fi

  # Check for status indicators
  if echo "$PAGE_TEXT" | grep -iq "coming soon"; then
    CURRENT_STATUS="COMING_SOON"
    echo "$(date +%Y-%m-%d) $(date +%H:%M:%S) IST: Status: Coming Soon" >> "$LOG_FILE"
  elif echo "$PAGE_TEXT" | grep -iqE "book|buy|register|tickets|book now"; then
    CURRENT_STATUS="BOOKABLE"
    echo "$(date +%Y-%m-%d) $(date +%H:%M:%S) IST: Status: BOOKABLE - ALERT" >> "$LOG_FILE"
  elif echo "$PAGE_TEXT" | grep -iq "sold out"; then
    CURRENT_STATUS="SOLD_OUT"
    echo "$(date +%Y-%m-%d) $(date +%H:%M:%S) IST: Status: Sold Out" >> "$LOG_FILE"
  elif echo "$PAGE_TEXT" | grep -iq "blocked\|cloudflare"; then
    CURRENT_STATUS="BLOCKED"
    echo "$(date +%Y-%m-%d) $(date +%H:%M:%S) IST: Cloudflare blocked" >> "$LOG_FILE"
  else
    CURRENT_STATUS="UNKNOWN"
    echo "$(date +%Y-%m-%d) $(date +%H:%M:%S) IST: Status: Unknown" >> "$LOG_FILE"
    echo "Content: $PAGE_TEXT" >> "$LOG_FILE"
  fi
else
  echo "$(date +%Y-%m-%d) $(date +%H:%M:%S) IST: Browserless request failed" >> "$LOG_FILE"
  echo "FAILED"
  exit 1
fi

# Check if status changed from previous
if [ -f "$STATUS_FILE" ]; then
  PREV_STATUS=$(cat "$STATUS_FILE")
  echo "Previous: $PREV_STATUS, Current: $CURRENT_STATUS" >> "$LOG_FILE"

  if [ "$PREV_STATUS" = "COMING_SOON" ] && [ "$CURRENT_STATUS" = "BOOKABLE" ]; then
    echo "$(date +%Y-%m-%d) $(date +%H:%M:%S) IST: *** STATUS CHANGED TO BOOKABLE ***" >> "$LOG_FILE"
    echo "BOOKABLE_ALERT"
  fi
fi

# Save current status
echo "$CURRENT_STATUS" > "$STATUS_FILE"

# Output current status
echo "$CURRENT_STATUS"
