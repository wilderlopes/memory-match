#!/bin/bash

# Flask Docker Game Runner
# Usage: ./run.sh [options]
# NOTE: Run ./build.sh first to build the Docker image

CONTAINER_NAME="flask-guessing-game"
IMAGE_NAME="flask-guessing-game"
PORT=5000
DETACHED=false
MOUNT_LOCAL=false

# Function to display usage
usage() {
    echo "Usage: $0 [options]"
    echo ""
    echo "NOTE: Make sure to run './build.sh' first to build the Docker image"
    echo ""
    echo "Options:"
    echo "  -d, --detached     Run container in detached mode (background)"
    echo "  -m, --mount        Mount local files for development (live reload)"
    echo "  -p, --port PORT    Specify port (default: 5000)"
    echo "  -t, --tag TAG      Specify image tag (default: flask-guessing-game)"
    echo "  -h, --help         Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0                 # Run in interactive mode"
    echo "  $0 -d              # Run in detached mode"
    echo "  $0 -m              # Run with local file mounting for development"
    echo "  $0 -d -m           # Run detached with local file mounting"
    echo "  $0 -p 8080         # Run on port 8080"
    echo "  $0 -t my-game      # Run with custom image tag"
    exit 1
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -d|--detached)
            DETACHED=true
            shift
            ;;
        -m|--mount)
            MOUNT_LOCAL=true
            shift
            ;;
        -p|--port)
            PORT="$2"
            shift 2
            ;;
        -t|--tag)
            IMAGE_NAME="$2"
            shift 2
            ;;
        -h|--help)
            usage
            ;;
        *)
            echo "Unknown option: $1"
            usage
            ;;
    esac
done

# Check if Docker image exists
echo "🐳 Flask Docker Game Runner"
echo "============================"
echo "Image: ${IMAGE_NAME}"
echo "Port: ${PORT}"
echo ""

if ! docker images -q "${IMAGE_NAME}" >/dev/null 2>&1; then
    echo "❌ Error: Docker image '${IMAGE_NAME}' not found!"
    echo "🔨 Please run './build.sh' first to build the Docker image"
    exit 1
fi

# Stop and remove existing container if it exists
echo "🔍 Checking for existing container..."
if docker ps -a --format 'table {{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
    echo "🛑 Stopping and removing existing container: ${CONTAINER_NAME}"
    docker stop "${CONTAINER_NAME}" >/dev/null 2>&1
    docker rm "${CONTAINER_NAME}" >/dev/null 2>&1
    echo "✅ Existing container removed"
fi

# Prepare docker run command
DOCKER_ARGS=()
DOCKER_ARGS+=("--name" "${CONTAINER_NAME}")
DOCKER_ARGS+=("-p" "${PORT}:5000")

# Add detached mode if requested
if [ "$DETACHED" = true ]; then
    DOCKER_ARGS+=("-d")
fi

# Add volume mount if requested
if [ "$MOUNT_LOCAL" = true ]; then
    CURRENT_DIR=$(pwd)
    DOCKER_ARGS+=("-v" "${CURRENT_DIR}:/app")
    echo "📁 Mounting local directory for development: ${CURRENT_DIR}"
fi

# Run the container
echo ""
echo "🚀 Starting container..."
echo "Container name: ${CONTAINER_NAME}"
echo "Port mapping: ${PORT}:5000"
echo "Detached mode: ${DETACHED}"
echo "Local mount: ${MOUNT_LOCAL}"
echo ""

docker run "${DOCKER_ARGS[@]}" "${IMAGE_NAME}"

if [ $? -eq 0 ]; then
    if [ "$DETACHED" = true ]; then
        echo ""
        echo "✅ Container started successfully in detached mode!"
        echo "🌐 Open your browser and visit: http://localhost:${PORT}"
        echo ""
        echo "Container management commands:"
        echo "  View logs:    docker logs ${CONTAINER_NAME}"
        echo "  Stop:         docker stop ${CONTAINER_NAME}"
        echo "  Restart:      docker restart ${CONTAINER_NAME}"
        echo "  Remove:       docker rm ${CONTAINER_NAME}"
    else
        echo ""
        echo "Container stopped."
    fi
else
    echo "Error: Failed to start container"
    exit 1
fi