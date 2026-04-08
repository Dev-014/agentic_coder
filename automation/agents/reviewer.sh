#!/bin/bash

OPS_FILE=$1
CONTEXT_FILE=$2

OPS=$(cat "$OPS_FILE")
CONTEXT=$(cat "$CONTEXT_FILE")

PROMPT="You are a senior Java reviewer.

Project context:
$CONTEXT

Proposed code operations:
$OPS

Check strictly for:
- wrong file paths
- duplicate methods
- incorrect class names

Respond ONLY with:

APPROVED

or

REJECTED: <reason>
"

REQUEST=$(jq -n \
--arg msg "$PROMPT" \
'{model:"qwen/qwen3-32b",messages:[{role:"user",content:$msg}],temperature:0}')

RESPONSE=$(curl -s https://api.groq.com/openai/v1/chat/completions \
-H "Authorization: Bearer $OPENAI_API_KEY" \
-H "Content-Type: application/json" \
-d "$REQUEST")

CONTENT=$(echo "$RESPONSE" | jq -r '.choices[0].message.content')

# Remove thinking block
CONTENT=$(echo "$CONTENT" | sed '/<think>/,/<\/think>/d')

echo "Reviewer raw response:"
echo "$CONTENT"

# Extract decision
DECISION=$(echo "$CONTENT" | grep -E "APPROVED|REJECTED")

# Safety fallback
if [ -z "$DECISION" ]; then
  echo "REJECTED: reviewer response unclear"
  exit 1
fi

echo "$DECISION"
