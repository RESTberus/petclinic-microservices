#!/usr/bin/env bash
# Synchronize Helm charts and OpenAPI specs from the petclinic-microservices
# standalone repository into the parent RESTberus checkout.
#
# Usage: ./scripts/sync-to-restberus.sh [RESTBERUS_ROOT]
#   RESTBERUS_ROOT defaults to the parent directory of petclinic-microservices.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PETCLINIC_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
RESTBERUS_ROOT="${1:-$(cd "$PETCLINIC_ROOT/.." && pwd)}"

echo "Petclinic root: $PETCLINIC_ROOT"
echo "RESTberus root: $RESTBERUS_ROOT"

# --- Helm chart ---
HELM_SRC="$RESTBERUS_ROOT/helm/petclinic-microservices"
if [ ! -d "$HELM_SRC" ]; then
    echo "WARNING: $HELM_SRC does not exist. Helm charts are maintained directly under RESTberus."
fi

# --- OpenAPI specs ---
SPECS_DST="$RESTBERUS_ROOT/specs/petclinic-microservices"
mkdir -p "$SPECS_DST"

if [ -d "$PETCLINIC_ROOT/openapi" ]; then
    cp -v "$PETCLINIC_ROOT/openapi/"*.json "$SPECS_DST/" 2>/dev/null || true
    echo "OpenAPI specs synced to $SPECS_DST"
else
    echo "No openapi/ directory in petclinic repo (specs maintained directly in RESTberus)."
fi

echo "Sync complete."
