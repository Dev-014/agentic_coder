#!/bin/bash
set -e

PLAN_FILE=$1
BACKEND_ROOT=$2
TASK_FILE=$3

ERROR_LOG=~/automation/logs/build_error.log

mkdir -p ~/automation/logs

echo "Running AST engine..."

java -jar ~/automation/ast-java/target/ast-java-1.0-SNAPSHOT.jar \
"$BACKEND_ROOT" \
"$PLAN_FILE"

echo "Compiling project..."

cd "$BACKEND_ROOT"

if ! mvn -q -DskipTests package 2> "$ERROR_LOG"; then

    echo "Compilation failed. Attempting AI fix..."

    bash ~/automation/clawbot/fixer.sh \
    "$ERROR_LOG" \
    "$PLAN_FILE"

if [ ! -s ~/automation/plans/operations.json ]; then
    echo "No fix operations generated. Stopping."
    exit 1
fi

    echo "Re-running AST engine..."

    java -jar ~/automation/ast-java/target/ast-java-1.0-SNAPSHOT.jar \
    "$BACKEND_ROOT" \
    ~/automation/plans/operations.json

    echo "Recompiling after AI fix..."

    if ! mvn -q -DskipTests package 2>> "$ERROR_LOG"; then
        echo "Compilation still failing after AI fix."
        exit 1
    fi
fi

echo "Running verification tests..."

bash ~/automation/clawbot/verifier.sh "$BACKEND_ROOT"

git add .
git commit -m "ClawBot automated change" || true

echo "Automation completed"
