#!/bin/bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if feature name is provided
if [ $# -eq 0 ]; then
    print_error "Usage: $0 <feature-name>"
    print_error "Example: $0 user-profiles"
    exit 1
fi

FEATURE_NAME="$1"
WORKSPACE_DIR="$HOME/worktrees/sellup-mvp/${FEATURE_NAME}"
API_DIR="${WORKSPACE_DIR}/sellup-api"
FRONTEND_DIR="${WORKSPACE_DIR}/sellup-frontend"

print_status "Creating workspace for feature: ${FEATURE_NAME}"

# Create workspace directory
if [ -d "$WORKSPACE_DIR" ]; then
    print_warning "Workspace directory already exists: $WORKSPACE_DIR"
    read -p "Do you want to continue and overwrite? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_error "Aborted by user"
        exit 1
    fi
    rm -rf "$WORKSPACE_DIR"
fi

mkdir -p "$WORKSPACE_DIR"
print_success "Created workspace directory: $WORKSPACE_DIR"

# Create git worktrees for feature development
print_status "Creating git worktree for sellup-api..."
if [ -d "./sellup-api" ]; then
    cd "./sellup-api"
    
    # Check if we're in a git repository
    if ! git rev-parse --git-dir > /dev/null 2>&1; then
        print_error "sellup-api is not a git repository"
        exit 1
    fi
    
    # Create feature branch if it doesn't exist
    FEATURE_BRANCH="feature/${FEATURE_NAME}"
    if git show-ref --verify --quiet "refs/heads/${FEATURE_BRANCH}"; then
        print_warning "Branch ${FEATURE_BRANCH} already exists in sellup-api"
    else
        git branch "${FEATURE_BRANCH}"
        print_success "Created branch ${FEATURE_BRANCH} in sellup-api"
    fi
    
    # Create worktree
    git worktree add "${API_DIR}" "${FEATURE_BRANCH}"
    cd - > /dev/null
    print_success "Created git worktree for sellup-api at ${API_DIR}"
else
    print_error "sellup-api directory not found in current directory"
    exit 1
fi

print_status "Creating git worktree for sellup-frontend..."
if [ -d "./sellup-frontend" ]; then
    cd "./sellup-frontend"
    
    # Check if we're in a git repository
    if ! git rev-parse --git-dir > /dev/null 2>&1; then
        print_error "sellup-frontend is not a git repository"
        exit 1
    fi
    
    # Create feature branch if it doesn't exist
    FEATURE_BRANCH="feature/${FEATURE_NAME}"
    if git show-ref --verify --quiet "refs/heads/${FEATURE_BRANCH}"; then
        print_warning "Branch ${FEATURE_BRANCH} already exists in sellup-frontend"
    else
        git branch "${FEATURE_BRANCH}"
        print_success "Created branch ${FEATURE_BRANCH} in sellup-frontend"
    fi
    
    # Create worktree
    git worktree add "${FRONTEND_DIR}" "${FEATURE_BRANCH}"
    cd - > /dev/null
    print_success "Created git worktree for sellup-frontend at ${FRONTEND_DIR}"
else
    print_error "sellup-frontend directory not found in current directory"
    exit 1
fi

# Run setup.sh in both repositories
print_status "Running setup.sh in sellup-api..."
if [ -f "$API_DIR/setup.sh" ]; then
    cd "$API_DIR"
    chmod +x setup.sh
    ./setup.sh
    cd - > /dev/null
    print_success "API setup completed"
else
    print_warning "No setup.sh found in sellup-api, skipping..."
fi

print_status "Running setup.sh in sellup-frontend..."
if [ -f "$FRONTEND_DIR/setup.sh" ]; then
    cd "$FRONTEND_DIR"
    chmod +x setup.sh
    ./setup.sh
    print_status "Installing frontend dependencies..."
    yarn install
    cd - > /dev/null
    print_success "Frontend setup completed"
else
    print_warning "No setup.sh found in sellup-frontend, running yarn install..."
    if [ -d "$FRONTEND_DIR" ]; then
        cd "$FRONTEND_DIR"
        yarn install
        cd - > /dev/null
        print_success "Frontend dependencies installed"
    else
        print_error "Frontend directory does not exist: $FRONTEND_DIR"
        exit 1
    fi
fi

# Copy configuration files to workspace
print_status "Copying configuration files to workspace..."

# Copy CLAUDE.md if it exists
if [ -f "./CLAUDE.md" ]; then
    cp "./CLAUDE.md" "$WORKSPACE_DIR/"
    print_success "Copied CLAUDE.md to workspace"
else
    print_warning "CLAUDE.md not found in current directory"
fi

# Copy TASK.md if it exists
if [ -f "./TASK.md" ]; then
    cp "./TASK.md" "$WORKSPACE_DIR/"
    print_success "Copied TASK.md to workspace"
else
    print_warning "TASK.md not found in current directory"
fi

# Copy .mcp.json if it exists
if [ -f "./.mcp.json" ]; then
    cp "./.mcp.json" "$WORKSPACE_DIR/"
    print_success "Copied .mcp.json to workspace"
else
    print_warning ".mcp.json not found in current directory"
fi

# Copy sellup-frontend/.mcp.json to frontend worktree if it exists
if [ -f "./sellup-frontend/.mcp.json" ]; then
    cp "./sellup-frontend/.mcp.json" "$FRONTEND_DIR/"
    print_success "Copied sellup-frontend/.mcp.json to frontend worktree"
else
    print_warning "sellup-frontend/.mcp.json not found"
fi

# Copy sellup-api/.mcp.json to API worktree if it exists
if [ -f "./sellup-api/.mcp.json" ]; then
    cp "./sellup-api/.mcp.json" "$API_DIR/"
    print_success "Copied sellup-api/.mcp.json to API worktree"
else
    print_warning "sellup-api/.mcp.json not found"
fi

# Copy .claude/ directory if it exists
if [ -d "./.claude" ]; then
    cp -r "./.claude" "$WORKSPACE_DIR/"
    print_success "Copied .claude/ directory to workspace"
else
    print_warning ".claude/ directory not found in current directory"
fi

# Copy docs/ directory if it exists
if [ -d "./docs" ]; then
    cp -r "./docs" "$WORKSPACE_DIR/"
    print_success "Copied docs/ directory to workspace"
else
    print_warning "docs/ directory not found in current directory"
fi

# Copy VS Code configuration
if [ -d "./.vscode" ]; then
    cp -r "./.vscode" "$WORKSPACE_DIR/"
    print_success "Copied .vscode/ directory to workspace"
else
    print_warning ".vscode/ directory not found in current directory"
fi

# Copy start.sh if it exists
if [ -f "./start.sh" ]; then
    cp "./start.sh" "$WORKSPACE_DIR/"
    chmod +x "$WORKSPACE_DIR/start.sh"
    print_success "Copied start.sh to workspace"
else
    print_warning "start.sh not found in current directory"
fi

# Copy stop.sh if it exists
if [ -f "./stop.sh" ]; then
    cp "./stop.sh" "$WORKSPACE_DIR/"
    chmod +x "$WORKSPACE_DIR/stop.sh"
    print_success "Copied stop.sh to workspace"
else
    print_warning "stop.sh not found in current directory"
fi

# Extract API port from backend .env and configure frontend apps
print_status "Configuring frontend environment variables..."

API_ENV_FILE="$API_DIR/.env"
if [ -f "$API_ENV_FILE" ]; then
    # Extract port from API .env file
    BACKEND_PORT=$(grep -E "^PORT=" "$API_ENV_FILE" | cut -d'=' -f2 | tr -d ' "'"'"'')
    
    if [ -z "$BACKEND_PORT" ]; then
        print_warning "PORT not found in API .env file, using default port 3000"
        BACKEND_PORT="3000"
    fi
    
    print_status "Found API port: $BACKEND_PORT"
    
    # Function to configure .env file
    configure_env_file() {
        local env_file="$1"
        local env_name="$2"
        local example_file="${env_file}.example"
        
        # Create .env file if it doesn't exist
        if [ ! -f "$env_file" ]; then
            # Check if .env.example exists to copy from
            if [ -f "$example_file" ]; then
                cp "$example_file" "$env_file"
                print_status "Created .env for $env_name from .env.example"
            else
                touch "$env_file"
                print_status "Created empty .env for $env_name"
            fi
        fi
        
        # Add or update VITE_API_BASE_URL
        API_BASE_URL="http://localhost:${BACKEND_PORT}"
        
        if grep -q "^VITE_API_BASE_URL=" "$env_file"; then
            # Update existing line
            sed -i "s|^VITE_API_BASE_URL=.*|VITE_API_BASE_URL=${API_BASE_URL}|" "$env_file"
            print_success "Updated VITE_API_BASE_URL in $env_name"
        else
            # Add new line
            echo "VITE_API_BASE_URL=${API_BASE_URL}" >> "$env_file"
            print_success "Added VITE_API_BASE_URL to $env_name"
        fi
    }
    
    # Configure all 4 frontend .env files
    
    # 1. Main frontend .env
    configure_env_file "$FRONTEND_DIR/.env" "frontend root"
    
    # 2. Admin app .env
    configure_env_file "$FRONTEND_DIR/apps/admin/.env" "admin app"
    
    # 3. Dealer app .env
    configure_env_file "$FRONTEND_DIR/apps/dealer/.env" "dealer app"
    
    # 4. Marketplace app .env
    configure_env_file "$FRONTEND_DIR/apps/marketplace/.env" "marketplace app"
    
else
    print_warning "API .env file not found, skipping frontend configuration"
fi

print_success "Workspace setup completed!"
print_status "Workspace location: $WORKSPACE_DIR"
print_status "API worktree: $API_DIR (branch: feature/${FEATURE_NAME})"
print_status "Frontend worktree: $FRONTEND_DIR (branch: feature/${FEATURE_NAME})"

if [ ! -z "$BACKEND_PORT" ]; then
    print_status "API will run on: http://localhost:$BACKEND_PORT"
    print_status "Frontend apps configured to use API at: http://localhost:$BACKEND_PORT"
fi

print_status "To start development:"
print_status "1. Terminal 1: cd $API_DIR && yarn start:dev"
print_status "2. Terminal 2: cd $FRONTEND_DIR && yarn dev:all"

print_status "Git workflow:"
print_status "- Both repositories are on feature/${FEATURE_NAME} branches"
print_status "- Changes will be tracked separately in each worktree"
print_status "- Use 'git worktree remove' to clean up when done"

print_status "Opening workspace in VS Code..."
code $WORKSPACE_DIR