#!/bin/bash

# startComfyUI.sh - Start ComfyUI and wait for user to stop it

# Change to the directory where this script is located
# (assumes docker-compose.yml is in the same directory)
cd "$(dirname "$0")"

echo "=========================================="
echo "Starting ComfyUI..."
echo "=========================================="
echo ""

# Start ComfyUI in detached mode
docker compose up -d

# Wait a moment for the container to start
sleep 3

# Check if container is running
if docker compose ps | grep -q "running"; then
    echo "✓ ComfyUI is now running!"
    echo ""
    echo "=========================================="
    echo "  Open http://localhost:8188 to use it"
    echo "=========================================="
    echo ""
    echo "Press Ctrl+C to stop ComfyUI..."
    echo ""
    
    # Wait for Ctrl+C
    trap 'echo ""; echo "Stopping ComfyUI..."; docker compose down; echo "✓ ComfyUI stopped."; exit 0' INT
    
    # Keep the script running and optionally show logs
    docker compose logs -f comfyui
else
    echo "✗ Failed to start ComfyUI. Check the logs:"
    docker compose logs comfyui
    exit 1
fi
