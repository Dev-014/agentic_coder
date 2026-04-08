#!/bin/bash
PLAN_FILE=$1

OPERATIONS=$(jq -c '.operations[]' "$PLAN_FILE")

for op in $OPERATIONS; do
  TYPE=$(echo $op | jq -r '.type')
  FILE=$(echo $op | jq -r '.file')
  TARGET=$(echo $op | jq -r '.target')
  CONTENT=$(echo $op | jq -r '.content')

  java -cp target/classes com.schoolerp.ast.AstModifier \
       "$TYPE" "$FILE" "$TARGET" "$CONTENT"
done
