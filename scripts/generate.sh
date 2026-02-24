#!/bin/bash
# Generate Gamma presentation with export
# Usage: ./generate.sh <content_file> [num_slides] [format: pptx|pdf]

set -e

CONTENT_FILE="${1:--}"
NUM_SLIDES="${2:-10}"
EXPORT_FORMAT="${3:-pptx}"
MAX_WAIT=300  # 5 minutes max

# Load API key
GAMMA_CONFIG="$HOME/.config/gamma/credentials.json"
if [[ ! -f "$GAMMA_CONFIG" ]]; then
  echo "Error: Gamma credentials not found at $GAMMA_CONFIG" >&2
  exit 1
fi

API_KEY=$(jq -r '.api_key // .apiKey' "$GAMMA_CONFIG")
if [[ -z "$API_KEY" || "$API_KEY" == "null" ]]; then
  echo "Error: Invalid API key in $GAMMA_CONFIG" >&2
  exit 1
fi

# Read content from file or stdin
if [[ "$CONTENT_FILE" == "-" ]]; then
  CONTENT=$(cat)
else
  CONTENT=$(cat "$CONTENT_FILE")
fi

# Escape content for JSON
CONTENT_JSON=$(echo "$CONTENT" | jq -Rs .)

# Start generation
echo "Starting generation..." >&2
RESPONSE=$(curl -s -X POST "https://public-api.gamma.app/v1.0/generations" \
  -H "X-API-KEY: $API_KEY" \
  -H "Content-Type: application/json" \
  -d "{
    \"inputText\": $CONTENT_JSON,
    \"format\": \"presentation\",
    \"textMode\": \"preserve\",
    \"numCards\": $NUM_SLIDES,
    \"exportAs\": \"$EXPORT_FORMAT\"
  }")

GEN_ID=$(echo "$RESPONSE" | jq -r '.generationId')
if [[ -z "$GEN_ID" || "$GEN_ID" == "null" ]]; then
  echo "Error: Failed to start generation" >&2
  echo "$RESPONSE" >&2
  exit 1
fi

echo "Generation ID: $GEN_ID" >&2

# Poll for completion
ELAPSED=0
while [[ $ELAPSED -lt $MAX_WAIT ]]; do
  STATUS_RESPONSE=$(curl -s "https://public-api.gamma.app/v1.0/generations/$GEN_ID" \
    -H "X-API-KEY: $API_KEY")
  
  STATUS=$(echo "$STATUS_RESPONSE" | jq -r '.status')
  
  if [[ "$STATUS" == "completed" ]]; then
    echo "Generation completed!" >&2
    echo "$STATUS_RESPONSE" | jq .
    exit 0
  elif [[ "$STATUS" == "failed" ]]; then
    echo "Generation failed!" >&2
    echo "$STATUS_RESPONSE" | jq . >&2
    exit 1
  fi
  
  echo "Status: $STATUS (${ELAPSED}s elapsed)..." >&2
  sleep 5
  ELAPSED=$((ELAPSED + 5))
done

echo "Timeout waiting for generation" >&2
exit 1
