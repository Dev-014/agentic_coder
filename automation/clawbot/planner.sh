#!/bin/bash
set -e

source "$(dirname "$0")/config.env"

TASK_FILE=$1
PLAN_FILE=$2

if [ -z "$TASK_FILE" ] || [ -z "$PLAN_FILE" ]; then
  echo "Usage: planner.sh <task_file> <plan_file>"
  exit 1
fi

TASK_CONTENT=$(cat "$TASK_FILE")

PROJECT_ROOT="/school-erp/backend-java"

# Load project metadata
PROJECT_META=$(cat ~/automation/context/project.json)

BASE_PACKAGE=$(echo "$PROJECT_META" | jq -r '.base_package')
BASE_PATH=$(echo "$BASE_PACKAGE" | tr '.' '/')

# Generate project context
CONTEXT=$(bash ~/automation/context/project_context.sh "$PROJECT_ROOT")

PROMPT="You are a senior Java Spring Boot developer.

You are modifying an EXISTING project.

================================
CRITICAL RULES
================================

Base package:
$BASE_PACKAGE

All Java files MUST exist under:

src/main/java/$BASE_PATH/

VALID examples:

src/main/java/$BASE_PATH/service/StudentService.java
src/main/java/$BASE_PATH/controller/StudentController.java
src/main/java/$BASE_PATH/repository/StudentRepository.java

INVALID examples:

com/example/*
src/main/java/com/example/*
random paths outside base package

Never create files outside the base package.

================================
AST OPERATION RULES
================================

Allowed operation types ONLY:

add_method
add_field

DO NOT generate:
add_class
delete_method
modify_class
any other type

Only modify existing classes.

================================
PROJECT CONTEXT
================================

$CONTEXT

================================
TASK
================================

Convert the task into minimal AST operations.

Rules:

• Only generate operations required for the task
• Do NOT duplicate existing methods
• Use correct class names from the project
• Use correct file paths
• If new annotations/classes are used, assume imports will be handled later
• Methods must be valid Java declarations

================================
OUTPUT FORMAT (STRICT JSON)
================================

{
  \"operations\": [
    {
      \"file\": \"src/main/java/$BASE_PATH/.../File.java\",
      \"type\": \"add_method | add_field\",
      \"class\": \"ClassName\",
      \"code\": \"valid java declaration\"
    }
  ]
}

Return ONLY JSON.
No explanation.
No text outside JSON.
"

REQUEST=$(jq -n \
  --arg sys "$PROMPT" \
  --arg usr "$TASK_CONTENT" \
  '{
    model:"qwen/qwen3-32b",
    temperature:0,
    max_completion_tokens:1024,
    top_p:0.95,
    stream:false,
    messages:[
      {role:"system",content:$sys},
      {role:"user",content:$usr}
    ]
  }')

RESPONSE=$(curl -s https://api.groq.com/openai/v1/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $OPENAIAPIKEY" \
  -d "$REQUEST")

echo "$RESPONSE" > ~/automation/clawbot/ai_response.txt

ERROR=$(echo "$RESPONSE" | jq -r '.error.message // empty')

if [ ! -z "$ERROR" ]; then
  echo "AI API ERROR:"
  echo "$ERROR"
  exit 1
fi

CONTENT=$(echo "$RESPONSE" | jq -r '.choices[0].message.content')

# Remove reasoning blocks
CONTENT=$(echo "$CONTENT" | sed '/<think>/,/<\/think>/d')

########################################
# PARSE JSON
########################################

if echo "$CONTENT" | jq -e '.operations' >/dev/null 2>&1; then
  echo "$CONTENT" | jq '.operations' > "$PLAN_FILE"

elif echo "$CONTENT" | jq -e 'type=="array"' >/dev/null 2>&1; then
  echo "$CONTENT" | jq '.' > "$PLAN_FILE"

else
  echo "AI returned unexpected format:"
  echo "$CONTENT"
  exit 1
fi

echo "Planner generated plan"

########################################
# VALIDATE FILE PATHS
########################################

echo "Validating file paths..."

while read -r FILE; do

  FULL_PATH="$PROJECT_ROOT/$FILE"

  if [ ! -f "$FULL_PATH" ]; then
    echo "ERROR: AI generated invalid path -> $FILE"
    exit 1
  fi

done < <(jq -r '.[].file' "$PLAN_FILE")

echo "Path validation passed"

########################################
# VALIDATE OPERATION TYPES
########################################

echo "Validating operation types..."

while read -r TYPE; do

  if [[ "$TYPE" != "add_method" && "$TYPE" != "add_field" ]]; then
    echo "ERROR: Invalid operation type generated -> $TYPE"
    exit 1
  fi

done < <(jq -r '.[].type' "$PLAN_FILE")

echo "Operation type validation passed"

echo "Planner finished successfully"
