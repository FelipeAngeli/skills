#!/bin/bash
set -e

# Get the directory where this script is located (global hooks directory)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"
cat | npx tsx skill-activation-prompt.ts
