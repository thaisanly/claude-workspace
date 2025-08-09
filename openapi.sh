#!/bin/bash

# Build OpenAPI documentation for all frontend repositories

# Color codes for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    local color=$1
    local message=$2
    echo -e "${color}${message}${NC}"
}

# Base directory (absolute path)
BASE_DIR=$(cd "$(dirname "$0")" && pwd)

# Frontend repositories
FRONTEND_REPOS=("sellup-frontend")

# Check if API server is running
API_URL="${VITE_API_BASE_URL:-http://localhost:3000}"
print_status $YELLOW "Checking if API server is running at $API_URL..."

if ! curl -s -o /dev/null -w "%{http_code}" "$API_URL/api-docs.json" | grep -q "200"; then
    print_status $RED "Error: API server is not running at $API_URL"
    print_status $RED "Please start the API server first with 'cd sellup-api && yarn start:dev'"
    exit 1
fi

print_status $GREEN "API server is running!"

# Build OpenAPI for each frontend repository
for repo in "${FRONTEND_REPOS[@]}"; do
    print_status $YELLOW "\nBuilding OpenAPI documentation for $repo..."
    
    if [ ! -d "$BASE_DIR/$repo" ]; then
        print_status $RED "Error: Directory $repo not found"
        continue
    fi
    
    cd "$BASE_DIR/$repo"
    
    # Check if package.json exists
    if [ ! -f "package.json" ]; then
        print_status $RED "Error: package.json not found in $repo"
        cd "$BASE_DIR"
        continue
    fi
    
    # Check if openapi:build script exists
    if ! grep -q '"openapi:build"' package.json; then
        print_status $RED "Error: openapi:build script not found in $repo/package.json"
        cd "$BASE_DIR"
        continue
    fi
    
    # Run openapi:build
    print_status $GREEN "Running 'yarn openapi:build' in $repo..."
    if yarn openapi:build; then
        print_status $GREEN "✓ Successfully built OpenAPI documentation for $repo"
    else
        print_status $RED "✗ Failed to build OpenAPI documentation for $repo"
    fi
    
    cd "$BASE_DIR"
done

print_status $GREEN "\nOpenAPI documentation build process completed!"
print_status $YELLOW "\nSummary:"
for repo in "${FRONTEND_REPOS[@]}"; do
    if [ -d "$BASE_DIR/$repo" ] && [ -f "$BASE_DIR/$repo/common/types/schema.d.ts" ]; then
        TIMESTAMP=$(date -r "$BASE_DIR/$repo/common/types/schema.d.ts" "+%Y-%m-%d %H:%M:%S" 2>/dev/null || echo "unknown")
        print_status $GREEN "  ✓ $repo - Types generated successfully (last updated: $TIMESTAMP)"
    else
        print_status $RED "  ✗ $repo - Types not found or directory missing"
    fi
done
