# Memory Match Game - Flask Docker Demo

A fun and colorful browser-based memory matching game built with Flask and deployed using Docker. Perfect for kids and adults alike!

## Game Description

Test your memory by finding matching pairs of cards! Flip two cards at a time to find identical symbols. The game features:
- 🐶 **Kid-friendly symbols**: Cute animals and fun icons like puppies, kittens, stars, and rainbows
- 🎯 **Match pairs**: Find all matching pairs to win
- ⏱️ **Beat your time**: Try to complete the game as quickly as possible
- 🧠 **Memory challenge**: Remember where cards are located

Features:
- **3 Difficulty levels**: Easy (4x4), Medium (4x6), Hard (4x8)
- **Smooth card flip animations** with 3D effects
- **Real-time stats tracking** (moves, matches, timer)
- **Victory celebration** with final scores
- **Kid-friendly design** with bright colors and fun emojis
- **Responsive layout** that works on desktop, tablet, and mobile
- **Automatic game start** - ready to play immediately

## Quick Start with Docker

### Easy Way (Recommended)

Use the provided shell scripts for convenient container management:

```bash
# Make scripts executable (first time only)
chmod +x build.sh run.sh

# Step 1: Build the Docker image
./build.sh

# Step 2: Run the container
./run.sh                 # Interactive mode (default)
./run.sh -d              # Detached mode (background)
./run.sh -m              # With local file mounting for development
./run.sh -d -m           # Detached + development mode
./run.sh -p 8080         # Custom port
./run.sh -t my-game      # Custom image tag

# Build options
./build.sh -f            # Force rebuild (remove existing image)
./build.sh --no-cache    # Build without Docker cache
./build.sh -t my-game    # Build with custom tag

# Show help
./build.sh -h
./run.sh -h
```

### Manual Docker Commands

1. **Build the Docker image:**
   ```bash
   docker build -t flask-guessing-game .
   ```

2. **Run the container:**
   ```bash
   # Basic run
   docker run -p 5000:5000 flask-guessing-game
   
   # Run in detached mode
   docker run -d -p 5000:5000 --name flask-game flask-guessing-game
   
   # Run with local file mounting for development
   docker run -p 5000:5000 -v $(pwd):/app flask-guessing-game
   ```

3. **Open your browser and visit:**
   ```
   http://localhost:5000
   ```

The shell scripts provide convenient container management:
- **`build.sh`**: Handles Docker image building with various options
- **`run.sh`**: Manages container execution with automatic cleanup and flexible configuration

## Alternative: Run Locally (without Docker)

If you prefer to run without Docker:

1. **Install Python dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

2. **Run the Flask app:**
   ```bash
   python app.py
   ```

3. **Visit http://localhost:5000 in your browser**

## File Structure

```
.
├── app.py                 # Flask application with game logic
├── templates/
│   └── index.html        # HTML template with CSS and JavaScript
├── requirements.txt      # Python dependencies
├── Dockerfile           # Docker configuration
├── build.sh             # Shell script for building Docker image
├── run.sh               # Shell script for running containers
└── README.md           # This file
```

## How It Works

- **Backend (Flask)**: Manages game state, generates shuffled card decks, and handles card matching logic
- **Frontend (HTML/CSS/JS)**: Provides an interactive card game interface with flip animations and communicates with Flask via AJAX
- **Docker**: Containerizes the entire application for easy deployment anywhere

## Game Mechanics

1. **Start**: Select difficulty and click "New Game"
2. **Play**: Click cards to flip them (max 2 at a time)
3. **Match**: If two cards match, they stay face up
4. **No Match**: If cards don't match, they flip back after 1.5 seconds
5. **Win**: Match all pairs to complete the game and see your final score!

## Customization Ideas

Want to enhance the game? Here are some ideas:

- **Add new card symbols**: Modify `CARD_SYMBOLS` in `app.py` (foods, vehicles, etc.)
- **Create new difficulty levels**: Add more grid sizes and pair counts
- **Add sound effects**: Include flip/match/win sound effects
- **Implement high scores**: Save best times and moves for each difficulty
- **Add themes**: Create different card themes (animals, space, food)
- **Multiplayer mode**: Add turn-based gameplay for multiple players
- **Power-ups**: Add special cards with bonus effects

Enjoy the memory challenge! 🧠✨