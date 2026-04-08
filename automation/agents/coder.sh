#!/bin/bash

PLAN_FILE=$1
OPS_FILE=$2
CONTEXT_FILE=$3

PLAN=$(cat "$PLAN_FILE")
CONTEXT=$(cat "$CONTEXT_FILE")

PROMPT="You are a Java developer.

Project structure:
$CONTEXT

Plan:
$PLAN

Generate AST operations JSON.

Format:

{
  \"operations\": [
    {
      \"file\": \"relative path\",
      \"type\": \"add_method\",
      \"class\": \"ClassName\",
      \"code\": \"valid java code\"
    }
  ]
}

Return JSON only.
"

REQUEST=$(jq -n \
--arg msg "$PROMPT" \
'{model:"qwen/qwen3-32b",messages:[{role:"user",content:$msg}],temperature:0}')

RESPONSE=$(curl -s https://api.groq.com/openai/v1/chat/completions \
-H "Authorization: Bearer $OPENAI_API_KEY" \
-H "Content-Type: application/json" \
-d "$REQUEST")

CONTENT=$(echo "$RESPONSE" | jq -r '.choices[0].message.content')

CONTENT=$(echo "$CONTENT" | sed '/<think>/,/<\/think>/d')

echo "$CONTENT" | jq '.operations' > "$OPS_FILE"
