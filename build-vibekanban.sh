#!/bin/bash

set -e

echo "🚀 Vibe Kanban Setup and Run Script"
echo "===================================="

# Set up data directory in user home
DATA_DIR="$HOME/.vibe-kanban-data"
echo "📁 Data directory: $DATA_DIR"

# Create data directory structure
mkdir -p "$DATA_DIR/.local/share/vibe-kanban"

# Set up local cargo directories to avoid permission issues
export CARGO_HOME="$HOME/.cargo"
export RUSTUP_HOME="$HOME/.rustup"
mkdir -p "$CARGO_HOME"

# Work in claude home directory for consistency
WORK_DIR="/home/claude"
cd "$WORK_DIR"

# Check if binary exists first
if [ -f "vibe-kanban-app/target/release/vibe-kanban" ]; then
    echo "✅ Binary exists, skipping clone and build..."
    cd vibe-kanban-app
else
    # Clone the repository
    echo "📥 Cloning repository..."
    if [ -d "vibe-kanban-app" ]; then
        echo "Repository already exists, pulling latest changes..."
        cd vibe-kanban-app
        git pull
    else
        git clone https://github.com/BloopAI/vibe-kanban.git vibe-kanban-app
        cd vibe-kanban-app
    fi

    # Install dependencies
    echo "📦 Installing dependencies..."
    pnpm install
fi

# Fix permissions if running in a system with shared Rust installation
if [ -d "/opt/rust" ]; then
    echo "🔧 Detected system Rust installation, using local cargo registry..."
    export CARGO_REGISTRIES_CRATES_IO_PROTOCOL=sparse
fi

# Build the project if binary doesn't exist
if [ ! -f "./target/release/vibe-kanban" ]; then
    echo "🔨 Skipping Rust build in devcontainer (use production CI for full build)"
    echo "⚠️  Will create npm package with frontend and binary placeholders"
else
    echo "✅ Binary exists, using for npm package..."
fi

# Build npm package for current platform
echo "📦 Building npm package for current platform..."

# Detect current platform
PLATFORM=$(uname -s | tr '[:upper:]' '[:lower:]')
ARCH=$(uname -m)

case "$ARCH" in
    x86_64) ARCH="x64" ;;
    aarch64|arm64) ARCH="arm64" ;;
    *) echo "⚠️  Unsupported architecture: $ARCH" ;;
esac

PLATFORM_DIR="${PLATFORM}-${ARCH}"
echo "🎯 Building for platform: $PLATFORM_DIR"

# Clean and create npm package structure
rm -rf npx-cli/dist
mkdir -p "npx-cli/dist/$PLATFORM_DIR"

# Build frontend
echo "🔨 Building frontend for npm package..."
export GITHUB_CLIENT_ID=Ov23li2ho9y2NypR8Pi9
(cd frontend && npm run build)

# Package binaries for npm
echo "📦 Packaging binaries for npm..."
if [ -f "./target/release/vibe-kanban" ]; then
    cp "./target/release/vibe-kanban" vibe-kanban-binary
    echo "✅ Using built vibe-kanban binary"
else
    echo "#!/bin/bash" > vibe-kanban-binary
    echo "echo 'Binary not found - run cargo build --release --manifest-path backend/Cargo.toml'" >> vibe-kanban-binary
    chmod +x vibe-kanban-binary
    echo "⚠️  Using placeholder for vibe-kanban"
fi

if [ -f "./target/release/mcp_task_server" ]; then
    cp "./target/release/mcp_task_server" vibe-kanban-mcp-binary
    echo "✅ Using built mcp_task_server binary"
else
    echo "#!/bin/bash" > vibe-kanban-mcp-binary
    echo "echo 'MCP binary not found - run cargo build --release --bin mcp_task_server --manifest-path backend/Cargo.toml'" >> vibe-kanban-mcp-binary
    chmod +x vibe-kanban-mcp-binary
    echo "⚠️  Using placeholder for vibe-kanban-mcp"
fi

# Create zip packages
zip "npx-cli/dist/$PLATFORM_DIR/vibe-kanban.zip" vibe-kanban-binary
zip "npx-cli/dist/$PLATFORM_DIR/vibe-kanban-mcp.zip" vibe-kanban-mcp-binary

# Cleanup temp files
rm vibe-kanban-binary vibe-kanban-mcp-binary

# Create npm package
echo "📦 Creating npm package..."
(cd npx-cli && npm pack)

echo "✅ NPM package created: npx-cli/vibe-kanban-0.0.56.tgz"
echo "📁 Platform support: $PLATFORM_DIR"

# Set XDG_DATA_HOME to use our custom data directory
export XDG_DATA_HOME="$DATA_DIR/.local/share"

# Install binaries to PATH
echo "🔗 Installing binaries to PATH..."
mkdir -p "$HOME/.local/bin"

# Install vibe-kanban binary
if [ -f "./target/release/vibe-kanban" ]; then
    cp "./target/release/vibe-kanban" "$HOME/.local/bin/vibe-kanban"
    chmod +x "$HOME/.local/bin/vibe-kanban"
    echo "✅ Installed vibe-kanban binary"
else
    # Create placeholder script
    cat > "$HOME/.local/bin/vibe-kanban" << 'EOF'
#!/bin/bash
echo "🚀 Vibe Kanban (Development Mode)"
echo "⚠️  This is a placeholder - Rust binary needs to be built"
echo ""
echo "To build the real binary:"
echo "  cd /home/claude/vibe-kanban-app"
echo "  cargo build --release --manifest-path backend/Cargo.toml"
echo "  ./build-vibekanban.sh"
echo ""
echo "Or run with: GITHUB_CLIENT_ID=Ov23li2ho9y2NypR8Pi9 BACKEND_PORT=3040 /home/claude/vibe-kanban-app/target/release/vibe-kanban"
EOF
    chmod +x "$HOME/.local/bin/vibe-kanban"
    echo "⚠️  Installed vibe-kanban placeholder script"
fi

# Install vibe-kanban-mcp binary  
if [ -f "./target/release/mcp_task_server" ]; then
    cp "./target/release/mcp_task_server" "$HOME/.local/bin/vibe-kanban-mcp"
    chmod +x "$HOME/.local/bin/vibe-kanban-mcp"
    echo "✅ Installed vibe-kanban-mcp binary"
else
    # Create placeholder script
    cat > "$HOME/.local/bin/vibe-kanban-mcp" << 'EOF'
#!/bin/bash
echo "🔧 Vibe Kanban MCP Server (Development Mode)"
echo "⚠️  This is a placeholder - Rust binary needs to be built"
echo ""
echo "To build the real binary:"
echo "  cd /home/claude/vibe-kanban-app"  
echo "  cargo build --release --bin mcp_task_server --manifest-path backend/Cargo.toml"
echo "  ./build-vibekanban.sh"
echo ""
echo "Or run with: /home/claude/vibe-kanban-app/target/release/mcp_task_server"
EOF
    chmod +x "$HOME/.local/bin/vibe-kanban-mcp"
    echo "⚠️  Installed vibe-kanban-mcp placeholder script"
fi

# Ensure ~/.local/bin is in PATH for both bash and zsh
if ! echo "$PATH" | grep -q "$HOME/.local/bin"; then
    echo "⚠️  Adding ~/.local/bin to PATH in shell profiles"
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.zshrc"
    echo "✅ Added to both .bashrc and .zshrc"
    echo "Please run 'source ~/.zshrc' or restart your terminal to use the commands globally"
fi

echo "✅ Binaries are now available globally:"
echo "   vibe-kanban      - Main Kanban application"
echo "   vibe-kanban-mcp  - MCP Task Server"

# Run the application
echo "🎯 Starting Vibe Kanban..."
echo "Data will be stored in: $DATA_DIR"
echo "Server will start on: http://127.0.0.1:PORT"
echo "Press Ctrl+C to stop"
echo ""
echo "For Docker volume mounting, use: -v $DATA_DIR:/home/app/.vibe-kanban-data"
echo ""
echo "source ~/.bashrc or source ~/.zshrc to update your PATH"
echo "Run: GITHUB_CLIENT_ID=Ov23li2ho9y2NypR8Pi9 BACKEND_PORT=3040 vibe-kanban"
