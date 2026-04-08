#!/bin/bash

ERROR_FILE=$1

ERRORS=$(cat "$ERROR_FILE")

PROMPT="You are a Java debugging expert.

Compilation errors:

$ERRORS

Explain what code change is needed to fix this."
