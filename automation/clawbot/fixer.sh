#!/bin/bash

ERROR_LOG=$1
PLAN_FILE=$2

ERRORS=$(cat "$ERROR_LOG")

PROMPT="You are a Java Spring Boot Build Fixer.

Fix the following Java compilation errors.

Only generate JSON operations.

Allowed operations.
- add_import
- replace_code
- add_method
- create_class

Compilation errors:
$(cat $BUILD_LOG)


Return ONLY JSON like this:

{
  \"operations\": [
    {
      \"file\": \"path/to/file.java\",
      \"type\": \"add_import\",
      \"code\": \"import something;\"
    }
  ]
}

DO NOT rewrite entire classes.
DO NOT include class declarations.
"

REQUEST=$(jq -n \
--arg msg "$PROMPT" \
'{
  model:"qwen/qwen3-32b",
  messages:[{role:"user",content:$msg}],
  temperature:0,
  reasoning_effort:"none"
}')

RESPONSE=$(curl -s https://api.groq.com/openai/v1/chat/completions \
-H "Authorization: Bearer $OPENAI_API_KEY" \
-H "Content-Type: application/json" \
-d "$REQUEST")

echo "RAW API RESPONSE:"
echo "$RESPONSE"


CONTENT=$(echo "$RESPONSE" | jq -r '.choices[0].message.content')

echo "AI Fix Response:"
echo "$CONTENT"

# remove markdown fences
JSON=$(echo "$CONTENT" | sed 's/```json//g' | sed 's/```//g')

# extract operations
OPS=$(echo "$JSON" | jq -c '.operations' 2>/dev/null)

mkdir -p ~/automation/plans

if [ -z "$OPS" ] || [ "$OPS" = "null" ]; then
    echo "[]" > ~/automation/plans/operations.json
    echo "No fix operations generated."
else
    echo "$OPS" > ~/automation/plans/operations.json
    echo "Fix operations written."
fi
