#!/bin/bash
set -e

TASK_FILE=$1
PROJECT_ROOT=/school-erp/backend-java

echo "Generating project context..."

bash context/project_context.sh "$PROJECT_ROOT" \
> context/current_context.txt

if [ ! -s context/current_context.txt ];
then
  echo "ERROR: Project context generation failed"
exit 1
fi
echo "-----PROJECT CONTEXT -----"
cat context/current_context.txt
echo "---------------------"

bash agents/planner.sh \
"$TASK_FILE" \
plans/plan.json \
context/current_context.txt

bash agents/coder.sh \
plans/plan.json \
plans/operations.json \
context/current_context.txt

REVIEW=$(bash agents/reviewer.sh \
plans/operations.json \
context/current_context.txt)

echo "$REVIEW"

if [[ "$REVIEW" != *"APPROVED"* ]]; then
    echo "Reviewer rejected operations"
    exit 1
fi

bash clawbot/executor.sh \
plans/operations.json \
"$PROJECT_ROOT" \
"$TASK_FILE"
