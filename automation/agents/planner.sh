#!/bin/bash

TASK_FILE=$1
PLAN_FILE=$2
CONTEXT_FILE=$3

TASK=$(cat "$TASK_FILE")
CONTEXT=$(cat "$CONTEXT_FILE")

PROMPT="You are a senior software architect.

Project context:
$CONTEXT

Task:
$TASK

Create a step by step development plan.

Output JSON:

{
  \"steps\": [
    \"step1\",
    \"step2\"
  ]
}
"

REQUEST=$(jq -n \
--arg msg "$PROMPT" \
'{model:"qwen/qwen3-32b",messages:[{role:"user",content:$msg}],temperature:0}')

RESPONSE=$(curl -s https://api.groq.com/openai/v1/chat/completions \
-H "Authorization: Bearer $OPENAI_API_KEY" \
-H "Content-Type: application/json" \
-d "$REQUEST")

echo "$RESPONSE" | jq -r '.choices[0].message.content' > "$PLAN_FILE"
