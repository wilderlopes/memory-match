#!/bin/bash

# Flask Docker Game Builder
# Usage: ./build.sh [options]

IMAGE_NAME="flask-guessing-game"
FORCE_REBUILD=false
NO_CACHE=false

# Function to display usage
usage() {
    echo "Usage: $0 [options]"
    echo ""
    echo "Options:"
    echo "  -f, --force        Force rebuild (remove existing image first)"
    echo "  --no-cache         Build without using Docker cache"
    echo "  -t, --tag TAG      Specify custom image tag (default: flask-guessing-game)"
    echo "  -h, --help         Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0                 # Standard build"
    echo "  $0 -f              # Force clean rebuild"
    echo "  $0 --no-cache      # Build without cache"
    echo "  $0 -t my-game      # Build with custom tag"
    exit 1
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -f|--force)
            FORCE_REBUILD=true
            shift
            ;;
        --no-cache)
            NO_CACHE=true
            shift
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

echo "🐳 Flask Docker Game Builder"
echo "================================"
echo "Image name: ${IMAGE_NAME}"
echo "Force rebuild: ${FORCE_REBUILD}"
echo "No cache: ${NO_CACHE}"
echo ""

# Check if Dockerfile exists
if [ ! -f "Dockerfile" ]; then
    echo "❌ Error: Dockerfile not found in current directory"
    exit 1
fi

# Remove existing image if force rebuild is requested
if [ "$FORCE_REBUILD" = true ]; then
    echo "🗑️  Checking for existing image..."
    if docker images -q "${IMAGE_NAME}" >/dev/null 2>&1; then
        echo "🗑️  Removing existing image: ${IMAGE_NAME}"
        docker rmi "${IMAGE_NAME}" >/dev/null 2>&1
        if [ $? -eq 0 ]; then
            echo "✅ Existing image removed successfully"
        else
            echo "⚠️  Warning: Could not remove existing image (may be in use)"
        fi
    else
        echo "ℹ️  No existing image found"
    fi
    echo ""
fi

# Prepare build arguments
BUILD_ARGS=()
BUILD_ARGS+=("-t" "${IMAGE_NAME}")

if [ "$NO_CACHE" = true ]; then
    BUILD_ARGS+=("--no-cache")
    echo "🚫 Building without cache..."
else
    echo "🔨 Building Docker image..."
fi

BUILD_ARGS+=(".")

# Build the Docker image
echo "Running: docker build ${BUILD_ARGS[*]}"
echo ""

start_time=$(date +%s)
docker build "${BUILD_ARGS[@]}"
build_exit_code=$?
end_time=$(date +%s)
build_time=$((end_time - start_time))

echo ""
echo "================================"

if [ $build_exit_code -eq 0 ]; then
    echo "✅ Docker image built successfully!"
    echo "🏷️  Image tag: ${IMAGE_NAME}"
    echo "⏱️  Build time: ${build_time} seconds"
    echo ""
    echo "Image details:"
    docker images "${IMAGE_NAME}" --format "table {{.Repository}}\t{{.Tag}}\t{{.Size}}\t{{.CreatedAt}}"
    echo ""
    echo "🚀 Ready to run! Use: ./run.sh"
else
    echo "❌ Docker build failed!"
    echo "⏱️  Failed after: ${build_time} seconds"
    exit 1
fi