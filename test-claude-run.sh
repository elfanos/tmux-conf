#!/bin/bash

# test-claude-run.sh - Test script for claude-run.sh system

echo "Testing Claude Agent Management System..."
echo "========================================"

# Create a sample test file
cat > /tmp/sample_test.py << 'EOF'
def add(a, b):
    """Add two numbers together."""
    return a + b

def multiply(a, b):
    """Multiply two numbers together."""
    return a * b

def divide(a, b):
    """Divide two numbers."""
    if b == 0:
        raise ValueError("Cannot divide by zero")
    return a / b

if __name__ == "__main__":
    print("Testing math functions...")
    print(f"2 + 3 = {add(2, 3)}")
    print(f"4 * 5 = {multiply(4, 5)}")
    print(f"10 / 2 = {divide(10, 2)}")
EOF

echo "Created sample test file: /tmp/sample_test.py"
echo ""
echo "To test the system:"
echo "1. Run: ./claude-run.sh /tmp/sample_test.py"
echo "2. Select the 'test' agent from the fzf menu"
echo "3. The system will create a tmux session and run the test agent"
echo ""
echo "Available agents will be:"
echo "- test: Run unit tests and analyze test results"
echo "- review: Perform comprehensive code review"
echo "- debug: Help debug issues and analyze logs"
echo "- docs: Generate and improve documentation"
echo ""
echo "The agents directory will be created at: ~/.config/tmux/agents"