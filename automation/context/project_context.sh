#!/bin/bash

PROJECT_ROOT=$1
CONTEXT_FILE=~/automation/context/current_context.txt
SRC="$PROJECT_ROOT/src/main/java"

echo "Generating project context..."

# Safety check
if [ ! -d "$SRC" ]; then
  echo "ERROR: Source directory not found: $SRC"
  exit 1
fi

{
echo "PROJECT FILE STRUCTURE"
echo "======================"

find "$SRC" -name "*.java" | sed "s|$PROJECT_ROOT||"

echo ""
echo "PROJECT CLASS STRUCTURE"
echo "======================"

java -cp ~/automation/ast-java/target/ast-java-1.0-SNAPSHOT.jar \
com.clawbot.ast.ProjectIndexer \
"$PROJECT_ROOT"

} > "$CONTEXT_FILE"

echo "Context updated: $CONTEXT_FILE"
