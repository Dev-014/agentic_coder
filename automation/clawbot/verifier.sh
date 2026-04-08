#!/bin/bash
set -e

PROJECT_ROOT=$1

cd "$PROJECT_ROOT"

echo "Running verification..."

# compile + tests
mvn -q test || {
    echo "Verification failed"
    exit 1
}

echo "Verification passed"
