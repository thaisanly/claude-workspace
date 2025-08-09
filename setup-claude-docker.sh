#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_success() { echo -e "${GREEN}✓ $1${NC}"; }
print_error() { echo -e "${RED}✗ $1${NC}"; }
print_info() { echo -e "${YELLOW}→ $1${NC}"; }

# Function to find free port
find_free_port() {
    local start_port=$1
    local end_port=$2

    for port in $(seq $start_port $end_port); do
        if ! lsof -Pi :$port -sTCP:LISTEN -t >/dev/null 2>&1; then
            echo $port
            return 0
        fi
    done

    print_error "No free ports available in range $start_port-$end_port"
    return 1
}

# Function to validate branch name format
validate_branch_name() {
    local branch=$1
    # Accept both old format (MMDD-name) and new format (YYYYMMDDHHMMSS-name)
    if [[ ! "$branch" =~ ^[0-9]+-[a-zA-Z0-9-]+$ ]]; then
        print_error "Invalid branch name format. Expected: timestamp-feature-name (e.g., 20241222134530-add-login or 1222-add-login)"
        return 1
    fi
    return 0
}

# Function to get host database URL
get_host_database_url() {
    # Check backend .env for DATABASE_URL
    if [ -f "backend/.env" ]; then
        DATABASE_URL=$(grep "^DATABASE_URL=" backend/.env | cut -d '=' -f2-)
        if [ -n "$DATABASE_URL" ]; then
            # On macOS/Windows, use host.docker.internal
            # On Linux, use host network gateway (172.17.0.1)
            if [[ "$OSTYPE" == "linux-gnu"* ]]; then
                DATABASE_URL="${DATABASE_URL//localhost/172.17.0.1}"
                DATABASE_URL="${DATABASE_URL//127.0.0.1/172.17.0.1}"
            else
                DATABASE_URL="${DATABASE_URL//localhost/host.docker.internal}"
                DATABASE_URL="${DATABASE_URL//127.0.0.1/host.docker.internal}"
            fi
            echo "$DATABASE_URL"
            return 0
        fi
    fi
    
    print_error "DATABASE_URL not found in backend/.env"
    return 1
}

# Main function
main() {
    # Check if branch name is provided
    if [ $# -eq 0 ]; then
        print_error "Usage: $0 <branch-name>"
        print_info "Example: $0 20241222134530-feature-name"
        exit 1
    fi

    BRANCH_NAME=$1

    # Validate branch name format
    if ! validate_branch_name "$BRANCH_NAME"; then
        exit 1
    fi

    print_info "Setting up Docker workspace for branch: $BRANCH_NAME"

    # Check if required directories exist
    if [ ! -d "backend" ] || [ ! -d "frontend" ]; then
        print_error "Backend or frontend repository not found in current directory"
        exit 1
    fi

    # Check if Docker is running
    if ! docker info > /dev/null 2>&1; then
        print_error "Docker is not running. Please start Docker and try again."
        exit 1
    fi

    # Create worktrees directory if it doesn't exist
    mkdir -p worktrees

    # Check if worktree already exists
    if [ -d "worktrees/$BRANCH_NAME" ]; then
        print_info "Worktree for $BRANCH_NAME already exists, will use it"
    else
        # Create main worktree directory
        mkdir -p "worktrees/$BRANCH_NAME"

        # Setup backend worktree
        print_info "Creating backend worktree..."
        cd backend

        # Check if branch exists remotely or locally
        if git show-ref --verify --quiet "refs/heads/$BRANCH_NAME" || \
           git show-ref --verify --quiet "refs/remotes/origin/$BRANCH_NAME"; then
            git worktree add "../worktrees/$BRANCH_NAME/backend" "$BRANCH_NAME"
        else
            # Create new branch if it doesn't exist
            git worktree add -b "$BRANCH_NAME" "../worktrees/$BRANCH_NAME/backend"
        fi

        if [ $? -eq 0 ]; then
            print_success "Backend worktree created"
        else
            print_error "Failed to create backend worktree"
            exit 1
        fi

        cd ..

        # Setup frontend worktree
        print_info "Creating frontend worktree..."
        cd frontend

        # Check if branch exists remotely or locally
        if git show-ref --verify --quiet "refs/heads/$BRANCH_NAME" || \
           git show-ref --verify --quiet "refs/remotes/origin/$BRANCH_NAME"; then
            git worktree add "../worktrees/$BRANCH_NAME/frontend" "$BRANCH_NAME"
        else
            # Create new branch if it doesn't exist
            git worktree add -b "$BRANCH_NAME" "../worktrees/$BRANCH_NAME/frontend"
        fi

        if [ $? -eq 0 ]; then
            print_success "Frontend worktree created"
        else
            print_error "Failed to create frontend worktree"
            exit 1
        fi

        cd ..

        # Copy .env files
        print_info "Copying environment files..."

        if [ -f "backend/.env" ]; then
            cp "backend/.env" "worktrees/$BRANCH_NAME/backend/.env"
            print_success "Backend .env copied"
        else
            print_error "Backend .env not found"
        fi

        if [ -f "frontend/.env" ]; then
            cp "frontend/.env" "worktrees/$BRANCH_NAME/frontend/.env"
            print_success "Frontend .env copied"
        else
            print_error "Frontend .env not found"
        fi

        # Copy uploads directory
        print_info "Copying uploads directory..."
        if [ -d "backend/uploads" ]; then
            mkdir -p "worktrees/$BRANCH_NAME/backend/uploads"
            cp -r backend/uploads/* "worktrees/$BRANCH_NAME/backend/uploads/" 2>/dev/null || true
            print_success "Backend uploads copied"
        else
            mkdir -p "worktrees/$BRANCH_NAME/backend/uploads"
            print_info "Created empty uploads directory"
        fi
    fi

    # Get database URL
    print_info "Getting database connection..."
    DATABASE_URL=$(get_host_database_url)
    if [ $? -ne 0 ]; then
        exit 1
    fi
    print_success "Database URL configured for Docker"

    # Find free ports on host
    print_info "Finding available ports on host..."
    BACKEND_HOST_PORT=$(find_free_port 3000 3020)
    if [ $? -ne 0 ]; then
        exit 1
    fi
    print_success "Backend host port: $BACKEND_HOST_PORT"

    FRONTEND_HOST_PORT=$(find_free_port $((BACKEND_HOST_PORT + 1)) 3030)
    if [ $? -ne 0 ]; then
        exit 1
    fi
    print_success "Frontend host port: $FRONTEND_HOST_PORT"


    # Update worktree .env files with container ports and host URLs
    print_info "Updating worktree environment files..."
    
    # Update backend .env in worktree
    if [ -f "worktrees/$BRANCH_NAME/backend/.env" ]; then
        # Update PORT (container port)
        if grep -q "^PORT=" "worktrees/$BRANCH_NAME/backend/.env"; then
            sed -i '' "s/^PORT=.*/PORT=3000/" "worktrees/$BRANCH_NAME/backend/.env"
        else
            echo "PORT=3000" >> "worktrees/$BRANCH_NAME/backend/.env"
        fi
        
        # Update API_BASE_URL (use host port for external access)
        if grep -q "^API_BASE_URL=" "worktrees/$BRANCH_NAME/backend/.env"; then
            sed -i '' "s|^API_BASE_URL=.*|API_BASE_URL=http://localhost:$BACKEND_HOST_PORT|" "worktrees/$BRANCH_NAME/backend/.env"
        else
            echo "API_BASE_URL=http://localhost:$BACKEND_HOST_PORT" >> "worktrees/$BRANCH_NAME/backend/.env"
        fi
        
        # Update DATABASE_URL for Docker
        if grep -q "^DATABASE_URL=" "worktrees/$BRANCH_NAME/backend/.env"; then
            sed -i '' "s|^DATABASE_URL=.*|DATABASE_URL=$DATABASE_URL|" "worktrees/$BRANCH_NAME/backend/.env"
        else
            echo "DATABASE_URL=$DATABASE_URL" >> "worktrees/$BRANCH_NAME/backend/.env"
        fi
        
        print_success "Backend .env updated"
    fi

    # Update frontend .env in worktree
    if [ -f "worktrees/$BRANCH_NAME/frontend/.env" ]; then
        # Update VITE_PORT (container port)
        if grep -q "^VITE_PORT=" "worktrees/$BRANCH_NAME/frontend/.env"; then
            sed -i '' "s/^VITE_PORT=.*/VITE_PORT=3001/" "worktrees/$BRANCH_NAME/frontend/.env"
        else
            echo "VITE_PORT=3001" >> "worktrees/$BRANCH_NAME/frontend/.env"
        fi
        
        # Update VITE_API_BASE_URL (use host port for API access)
        if grep -q "^VITE_API_BASE_URL=" "worktrees/$BRANCH_NAME/frontend/.env"; then
            sed -i '' "s|^VITE_API_BASE_URL=.*|VITE_API_BASE_URL=http://localhost:$BACKEND_HOST_PORT|" "worktrees/$BRANCH_NAME/frontend/.env"
        else
            echo "VITE_API_BASE_URL=http://localhost:$BACKEND_HOST_PORT" >> "worktrees/$BRANCH_NAME/frontend/.env"
        fi
        
        print_success "Frontend .env updated"
    fi

    # Build Docker image (simplified without branch-specific tagging)
    print_info "Building Docker image..."
    docker build -f Dockerfile.dev -t sellup-dev:latest .
    if [ $? -ne 0 ]; then
        print_error "Failed to build Docker image"
        exit 1
    fi
    print_success "Docker image built successfully"

    # Stop existing container if running
    CONTAINER_NAME="sellup-dev-$BRANCH_NAME"
    if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        print_info "Stopping existing container..."
        docker stop $CONTAINER_NAME
        docker rm $CONTAINER_NAME
    fi

    # Start container
    print_info "Starting Docker container..."
    
    # Use named volume for Claude credentials (like devcontainer)
    CLAUDE_MOUNT="-v \"claude-code-config:/home/claude/.claude\""
    print_info "Using named volume for Claude credentials"
    
    # Check if we need to copy existing credentials to the volume
    if [ -d ".claude-auth" ] && [ -f ".claude-auth/.credentials.json" ]; then
        print_info "Copying existing credentials to Docker volume..."
        # Create a temporary container to copy files
        docker run --rm -v "$PWD/.claude-auth:/source:ro" -v "claude-code-config:/target" busybox sh -c "cp -r /source/. /target/ && chown -R 1000:1000 /target" 2>/dev/null || true
        print_success "Credentials copied to Docker volume"
    fi
    
    # Build Docker run command
    DOCKER_RUN_CMD="docker run -d \
        --name $CONTAINER_NAME \
        -e NODE_ENV=development \
        -e DATABASE_URL=\"$DATABASE_URL\" \
        -e PORT=3000 \
        -e VITE_PORT=3001 \
        -e API_BASE_URL=http://localhost:3000 \
        -e VITE_API_BASE_URL=http://localhost:3000 \
        -v \"$PWD/worktrees/$BRANCH_NAME:/app\" \
        -v \"$PWD/backend/uploads:/app/backend/uploads\" \
        -v \"sellup-backend-modules-$BRANCH_NAME:/app/backend/node_modules\" \
        -v \"sellup-frontend-modules-$BRANCH_NAME:/app/frontend/node_modules\" \
        -v \"sellup-yarn-cache:/yarn-cache\" \
        $CLAUDE_MOUNT \
        -p $BACKEND_HOST_PORT:3000 \
        -p $FRONTEND_HOST_PORT:3001 \
        sellup-dev:latest"
    
    # Execute the docker run command
    eval $DOCKER_RUN_CMD
    
    if [ $? -ne 0 ]; then
        print_error "Failed to start Docker container"
        print_info "If you see a 'mounts denied' error, you need to:"
        print_info "1. Open Docker Desktop"
        print_info "2. Go to Settings → Resources → File Sharing"
        print_info "3. Add $(pwd) to the shared paths"
        print_info "4. Apply & Restart Docker"
        exit 1
    fi
    print_success "Docker container started"

    # Wait for services to start
    print_info "Waiting for services to start..."
    sleep 5

    # Check if services are running
    CONTAINER_NAME="sellup-dev-$BRANCH_NAME"
    
    print_info "Checking service health..."
    if docker exec $CONTAINER_NAME curl -s http://localhost:3000/health > /dev/null 2>&1; then
        print_success "Backend is healthy"
    else
        print_info "Backend is still starting up..."
    fi

    # Check for task.md files
    TASK_INFO=""
    if [ -f "worktrees/$BRANCH_NAME/task.md" ]; then
        TASK_INFO="Found task.md in worktree root (will auto-execute)"
    elif [ -f "worktrees/$BRANCH_NAME/backend/task.md" ]; then
        TASK_INFO="Found task.md in backend"
    elif [ -f "worktrees/$BRANCH_NAME/frontend/task.md" ]; then
        TASK_INFO="Found task.md in frontend"
    fi

    # Summary
    echo ""
    print_success "Docker workspace setup completed!"
    echo ""
    echo "Summary:"
    echo "--------"
    echo "Branch: $BRANCH_NAME"
    echo "Container: $CONTAINER_NAME"
    echo "Backend: http://localhost:$BACKEND_HOST_PORT → container:3000 (tmux: backend-3000)"
    echo "Frontend: http://localhost:$FRONTEND_HOST_PORT → container:3001 (tmux: frontend-3001)"
    echo "API Docs: http://localhost:$BACKEND_HOST_PORT/api-docs"
    if [ -n "$TASK_INFO" ]; then
        echo "Task: $TASK_INFO (will auto-execute on container start)"
    fi
    echo ""
    echo "Useful commands:"
    echo "  View logs:           docker logs -f $CONTAINER_NAME"
    echo "  Enter container:     docker exec -it $CONTAINER_NAME bash"
    echo "  View backend logs:   docker exec -it $CONTAINER_NAME tmux attach -t backend-3000"
    echo "  View frontend logs:  docker exec -it $CONTAINER_NAME tmux attach -t frontend-3001"
    echo "  List tmux sessions:  docker exec -it $CONTAINER_NAME tmux ls"
    echo "  Stop container:      docker stop $CONTAINER_NAME"
    echo "  Remove container:    docker rm $CONTAINER_NAME"
    echo "  Restart container:   docker restart $CONTAINER_NAME"
    echo ""
    echo "Database connection:"
    echo "  The container connects to your host database"
    echo "  Make sure your database is running and accessible"
    echo ""
    echo "File changes:"
    echo "  Both backend and frontend code are mounted as volumes"
    echo "  Changes to files will be reflected immediately"
    echo "  Node modules are stored in Docker volumes for performance"
    echo ""
    echo "Task execution:"
    echo "  Create task.md in: worktrees/$BRANCH_NAME/task.md"
    echo "  Container will auto-detect and execute tasks on start/restart"
}

# Run main function
main "$@"
