#!/bin/bash

# claude-run.sh - Claude Agent Management System for tmux
# Manages and runs Claude agents in separate tmux sessions

set -e

CONFIG_DIR="$HOME/.config/tmux"
AGENTS_DIR="$CONFIG_DIR/agents"
CURRENT_FILE=""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Initialize agents directory if it doesn't exist
init_agents_dir() {
    if [ ! -d "$AGENTS_DIR" ]; then
        mkdir -p "$AGENTS_DIR"
        echo -e "${GREEN}Created agents directory: $AGENTS_DIR${NC}"
    fi
}

# Get current file path from PWD or passed argument
get_current_file() {
    if [ -n "$1" ]; then
        CURRENT_FILE="$1"
    else
        # Try to get the current file from various sources
        if [ -n "$PWD" ]; then
            # Look for common file types in current directory
            for ext in "*.py" "*.js" "*.ts" "*.go" "*.rs" "*.java" "*.cpp" "*.c" "*.sh"; do
                local files=($(ls $ext 2>/dev/null | head -1))
                if [ ${#files[@]} -gt 0 ]; then
                    CURRENT_FILE="$PWD/${files[0]}"
                    break
                fi
            done
        fi
    fi
    
    if [ -z "$CURRENT_FILE" ]; then
        CURRENT_FILE="$PWD"
    fi
}

# List available agents
list_agents() {
    if [ ! -d "$AGENTS_DIR" ] || [ -z "$(ls -A "$AGENTS_DIR" 2>/dev/null)" ]; then
        echo -e "${YELLOW}No agents found. Creating default agents...${NC}"
        create_default_agents
    fi
    
    find "$AGENTS_DIR" -name "*.conf" | sed 's|.*/||' | sed 's|\.conf$||'
}

# Create default agents
create_default_agents() {
    init_agents_dir
    
    # Test Agent
    cat > "$AGENTS_DIR/test.conf" << 'EOF'
NAME="Test Agent"
DESCRIPTION="Run unit tests and analyze test results"
PROMPT="You are a testing expert. Please analyze the current file and run appropriate tests. Focus on:\n1. Running existing tests\n2. Creating new tests if needed\n3. Analyzing test coverage\n4. Providing test improvement suggestions"
COMMANDS="npm test || pytest || go test || cargo test || make test"
EOF

    # Code Review Agent
    cat > "$AGENTS_DIR/review.conf" << 'EOF'
NAME="Code Review Agent"
DESCRIPTION="Perform comprehensive code review and suggestions"
PROMPT="You are a senior code reviewer. Please review the current file and provide:\n1. Code quality analysis\n2. Performance improvements\n3. Security considerations\n4. Best practices recommendations\n5. Refactoring suggestions"
COMMANDS=""
EOF

    # Debug Agent
    cat > "$AGENTS_DIR/debug.conf" << 'EOF'
NAME="Debug Agent"
DESCRIPTION="Help debug issues and analyze logs"
PROMPT="You are a debugging expert. Please help debug the current file by:\n1. Analyzing the code for potential issues\n2. Suggesting debugging strategies\n3. Reviewing error patterns\n4. Providing troubleshooting steps"
COMMANDS=""
EOF

    # Documentation Agent
    cat > "$AGENTS_DIR/docs.conf" << 'EOF'
NAME="Documentation Agent"
DESCRIPTION="Generate and improve documentation"
PROMPT="You are a documentation expert. Please help with documentation by:\n1. Generating comprehensive documentation\n2. Improving existing comments\n3. Creating README files\n4. Adding code examples\n5. Ensuring documentation clarity"
COMMANDS=""
EOF

    echo -e "${GREEN}Created default agents: test, review, debug, docs${NC}"
}

# Select agent using fzf
select_agent() {
    local agents
    agents=$(list_agents)
    
    if [ -z "$agents" ]; then
        echo -e "${RED}No agents available${NC}"
        exit 1
    fi
    
    local selected_agent
    selected_agent=$(echo "$agents" | fzf --prompt="Select Claude Agent: " --height=40% --border --preview="cat $AGENTS_DIR/{}.conf" --preview-window=right:50%)
    
    if [ -z "$selected_agent" ]; then
        echo -e "${YELLOW}No agent selected${NC}"
        exit 0
    fi
    
    echo "$selected_agent"
}

# Load agent configuration
load_agent_config() {
    local agent_name="$1"
    local config_file="$AGENTS_DIR/$agent_name.conf"
    
    if [ ! -f "$config_file" ]; then
        echo -e "${RED}Agent configuration not found: $config_file${NC}"
        exit 1
    fi
    
    source "$config_file"
}

# Create or switch to tmux session
create_tmux_session() {
    local session_name="claude-$1"
    local current_dir="$(dirname "$CURRENT_FILE")"
    
    if tmux has-session -t "$session_name" 2>/dev/null; then
        echo -e "${BLUE}Switching to existing session: $session_name${NC}"
        tmux switch-client -t "$session_name"
    else
        echo -e "${GREEN}Creating new session: $session_name${NC}"
        tmux new-session -d -s "$session_name" -c "$current_dir"
        tmux switch-client -t "$session_name"
    fi
}

# Run agent in tmux session
run_agent() {
    local agent_name="$1"
    local session_name="claude-$agent_name"
    
    load_agent_config "$agent_name"
    
    echo -e "${BLUE}Running $NAME...${NC}"
    echo -e "${YELLOW}Description: $DESCRIPTION${NC}"
    echo -e "${YELLOW}Current file: $CURRENT_FILE${NC}"
    
    # Create tmux session
    create_tmux_session "$agent_name"
    
    # Prepare Claude command
    local claude_cmd="claude"
    if [ -n "$COMMANDS" ]; then
        claude_cmd="$claude_cmd --commands='$COMMANDS'"
    fi
    
    # Send prompt to tmux session
    tmux send-keys -t "$session_name" "echo '${PROMPT}'" Enter
    tmux send-keys -t "$session_name" "echo 'Current file: $CURRENT_FILE'" Enter
    tmux send-keys -t "$session_name" "echo ''" Enter
    tmux send-keys -t "$session_name" "$claude_cmd" Enter
    
    # Split the pane for monitoring
    tmux split-window -t "$session_name" -h -p 30
    tmux send-keys -t "$session_name":0.1 "echo 'Agent: $NAME'" Enter
    tmux send-keys -t "$session_name":0.1 "echo 'File: $CURRENT_FILE'" Enter
    tmux send-keys -t "$session_name":0.1 "echo 'Status: Running...'" Enter
    
    # Focus on the main pane
    tmux select-pane -t "$session_name":0.0
}

# Main function
main() {
    # Check if required tools are available
    if ! command -v fzf &> /dev/null; then
        echo -e "${RED}fzf is required but not installed${NC}"
        exit 1
    fi
    
    if ! command -v tmux &> /dev/null; then
        echo -e "${RED}tmux is required but not installed${NC}"
        exit 1
    fi
    
    # Get current file
    get_current_file "$1"
    
    # Initialize agents directory
    init_agents_dir
    
    # Select agent
    local selected_agent
    selected_agent=$(select_agent)
    
    if [ -n "$selected_agent" ]; then
        run_agent "$selected_agent"
    fi
}

# Help function
show_help() {
    echo "Usage: $0 [FILE_PATH]"
    echo ""
    echo "Claude Agent Management System for tmux"
    echo ""
    echo "Options:"
    echo "  -h, --help    Show this help message"
    echo "  FILE_PATH     Specify the file to work with (optional)"
    echo ""
    echo "The script will:"
    echo "1. Show available Claude agents using fzf"
    echo "2. Create a new tmux session for the selected agent"
    echo "3. Run the agent with the current file context"
    echo ""
    echo "Agents are stored in: $AGENTS_DIR"
}

# Parse command line arguments
case "${1:-}" in
    -h|--help)
        show_help
        exit 0
        ;;
    *)
        main "$@"
        ;;
esac