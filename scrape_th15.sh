#!/bin/bash

# Base URL
BASE_URL="https://clashofclans-layouts.com"

# Create CSV header
echo "name,copy_link,image_url" > th15_bases.csv

# Counter
count=0
page=1

while [ $count -lt 25 ] && [ $page -le 5 ]; do
    echo "Fetching page $page..."

    if [ $page -eq 1 ]; then
        MAIN_PAGE="$BASE_URL/plans/th_15/"
    else
        MAIN_PAGE="$BASE_URL/plans/th_15/page_$page/"
    fi

    # Get all base page URLs from this page
    BASE_URLS=$(curl -s "$MAIN_PAGE" -A "Mozilla/5.0" | grep -oE 'href="/plans/th_15/[^"]+\.html"' | sed 's/href="//;s/"$//')

    # Process each base URL
    for base_page in $BASE_URLS; do
        if [ $count -ge 25 ]; then
            break
        fi

        full_url="$BASE_URL$base_page"
        echo "  Processing: $full_url"

        # Fetch the base page
        page_content=$(curl -s "$full_url" -A "Mozilla/5.0")

        # Extract the copy link
        copy_link=$(echo "$page_content" | grep -oE 'href="https://link.clashofclans.com/[^"]*"' | sed 's/href="//;s/"$//' | head -1)

        # Skip if no copy link found
        if [ -z "$copy_link" ]; then
            echo "    No copy link found, skipping"
            continue
        fi

        # Extract the image URL (get the main image, not just preview)
        image_url=$(echo "$page_content" | grep -oE 'src="/pics/th15_plans/[^"]+\.jpg"' | head -1)
        if [ -n "$image_url" ]; then
            image_url=$(echo "$image_url" | sed 's/src="//;s/"$//')
            image_url="$BASE_URL$image_url"
        fi

        # Extract the base name from the title tag
        name=$(echo "$page_content" | grep -oE '<title>[^<]+</title>' | sed 's/<title>//;s/<\/title>//' | sed 's/ - COC.*$//' | sed 's/ | Copy.*$//' | head -1)

        # If no title found, try to get from h1
        if [ -z "$name" ]; then
            name=$(echo "$page_content" | grep -oE '<h1>[^<]+</h1>' | sed 's/<h1>//;s/<\/h1>//' | head -1)
        fi

        # Sanitize name for CSV
        name=$(echo "$name" | tr -d '\n\r' | sed 's/"/\\"/g')

        # Write to CSV
        echo "\"$name\",\"$copy_link\",\"$image_url\"" >> th15_bases.csv

        count=$((count + 1))
        echo "    Added: $count"

        # Sleep to be polite to the server
        sleep 0.3
    done

    page=$((page + 1))
done

echo "Done! Extracted $count bases to th15_bases.csv"
