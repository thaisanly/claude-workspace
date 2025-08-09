#!/bin/bash

# SellUp MVP Upload Script
# This script uploads the backend API and frontend applications to the server
# 
# Prerequisites:
# 1. Configure SSH host in ~/.ssh/config (default: sellup_dev)
# 2. Make sure you have rsync and ssh installed
# 3. Test connection before upload: ./deploy.sh -t
#
# Example ~/.ssh/config entry:
#   Host sellup_dev
#     HostName your-server.com
#     User your-username
#     IdentityFile ~/.ssh/your-private-key
#     Port 22

set -e  # Exit on any error

# Configuration
SSH_HOST="sellup_dev"
BACKEND_DEST="~/sellup-mvp-backend"
FRONTEND_DEST="~/sellup-mvp-frontend"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to check if required tools are installed
check_dependencies() {
    print_status "Checking dependencies..."
    
    if ! command -v rsync &> /dev/null; then
        print_error "rsync is required but not installed. Please install rsync."
        exit 1
    fi
    
    if ! command -v ssh &> /dev/null; then
        print_error "ssh is required but not installed. Please install ssh."
        exit 1
    fi
    
    print_status "Dependencies check passed"
}

# Function to deploy backend
deploy_backend() {
    print_status "Starting backend upload..."
    
    # Check if backend directory exists
    if [ ! -d "sellup-api" ]; then
        print_error "Backend directory 'sellup-api' not found"
        exit 1
    fi
    
    # Create destination directory on server
    ssh "${SSH_HOST}" "mkdir -p ${BACKEND_DEST}"
    
    # Upload backend files
    print_status "Uploading backend files..."
    rsync -avz --delete \
        --exclude-from="sellup-api/.rsyncignore" \
        --progress \
        sellup-api/ \
        "${SSH_HOST}:${BACKEND_DEST}/"
    
    print_status "Backend upload completed successfully!"
}

# Function to deploy frontend
deploy_frontend() {
    print_status "Starting frontend upload..."
    
    # Check if frontend directory exists
    if [ ! -d "sellup-frontend" ]; then
        print_error "Frontend directory 'sellup-frontend' not found"
        exit 1
    fi
    
    # Create destination directory on server
    ssh "${SSH_HOST}" "mkdir -p ${FRONTEND_DEST}"
    
    # Upload frontend files
    print_status "Uploading frontend files..."
    rsync -avz --delete \
        --exclude-from="sellup-frontend/.rsyncignore" \
        --progress \
        sellup-frontend/ \
        "${SSH_HOST}:${FRONTEND_DEST}/"
    
    print_status "Frontend upload completed successfully!"
}

# Function to test server connection
test_connection() {
    print_status "Testing server connection..."
    
    if ssh -o ConnectTimeout=10 "${SSH_HOST}" "echo 'Connection successful'"; then
        print_status "Server connection test passed"
    else
        print_error "Failed to connect to server. Please check your SSH config for '${SSH_HOST}'."
        exit 1
    fi
}

# Function to show usage
show_usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "This script uploads backend and frontend to a server using SSH config."
    echo "Make sure you have configured SSH host '${SSH_HOST}' in ~/.ssh/config"
    echo ""
    echo "Options:"
    echo "  -h, --help      Show this help message"
    echo "  -b, --backend   Upload backend only"
    echo "  -f, --frontend  Upload frontend only"
    echo "  -t, --test      Test server connection only"
    echo "  -c, --config    Configure SSH host name"
    echo ""
    echo "Examples:"
    echo "  $0              Upload both backend and frontend"
    echo "  $0 -b           Upload backend only"
    echo "  $0 -f           Upload frontend only"
    echo "  $0 -t           Test server connection"
    echo "  $0 -c           Configure SSH host name"
    echo ""
    echo "Current SSH Host: ${SSH_HOST}"
    echo ""
    echo "Example ~/.ssh/config entry:"
    echo "  Host sellup_dev"
    echo "    HostName your-server.com"
    echo "    User your-username"
    echo "    IdentityFile ~/.ssh/your-private-key"
    echo "    Port 22"
}

# Function to configure server settings
configure_server() {
    print_status "Configuring SSH host..."
    
    read -r -p "Enter SSH config name (e.g., sellup_dev): " NEW_SSH_HOST
    
    # Update the script with new values
    sed -i.bak "s/SSH_HOST=\".*\"/SSH_HOST=\"${NEW_SSH_HOST}\"/" "$0"
    
    # Remove backup file
    rm "$0.bak"
    
    print_status "SSH configuration updated successfully!"
    print_status "SSH Host: ${NEW_SSH_HOST}"
    print_status "Make sure '${NEW_SSH_HOST}' is configured in your ~/.ssh/config file"
}

# Main upload function
main() {
    print_status "Starting SellUp MVP upload..."
    
    # Check if SSH host is configured
    if [ "$SSH_HOST" = "your-ssh-config-name" ]; then
        print_warning "SSH host not configured. Please run with -c option to configure SSH settings."
        exit 1
    fi
    
    check_dependencies
    test_connection
    
    case "${1:-all}" in
        -b|--backend)
            deploy_backend
            ;;
        -f|--frontend)
            deploy_frontend
            ;;
        -t|--test)
            print_status "Connection test completed successfully!"
            ;;
        -c|--config)
            configure_server
            ;;
        -h|--help)
            show_usage
            ;;
        all)
            deploy_backend
            deploy_frontend
            ;;
        *)
            print_error "Unknown option: $1"
            show_usage
            exit 1
            ;;
    esac
    
    print_status "Upload process completed!"
}

# Run main function with all arguments
main "$@"
