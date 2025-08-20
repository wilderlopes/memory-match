from flask import Flask, render_template, request, jsonify
import random
import time

app = Flask(__name__)

# Card symbols - kid-friendly emojis
CARD_SYMBOLS = [
    '🐶', '🐱', '🐭', '🐹', '🐰', '🦊', '🐻', '🐼',
    '🌟', '🌙', '☀️', '🌈', '⭐', '💫', '🔥', '❄️'
]

@app.route('/')
def index():
    return render_template('index.html')

@app.route('/new_game', methods=['POST'])
def new_game():
    data = request.json
    difficulty = data.get('difficulty', 'easy')
    
    # Set grid size based on difficulty
    if difficulty == 'easy':
        pairs = 8  # 4x4 grid
    elif difficulty == 'medium':
        pairs = 12  # 4x6 grid
    else:  # hard
        pairs = 16  # 4x8 grid
    
    # Create pairs of cards
    cards = []
    symbols = CARD_SYMBOLS[:pairs]
    
    for symbol in symbols:
        cards.append({'symbol': symbol, 'id': len(cards)})
        cards.append({'symbol': symbol, 'id': len(cards)})
    
    # Shuffle the cards
    random.shuffle(cards)
    
    game_state = {
        'cards': cards,
        'flipped': [],
        'matched': [],
        'moves': 0,
        'start_time': time.time(),
        'difficulty': difficulty
    }
    
    return jsonify(game_state)

@app.route('/flip_card', methods=['POST'])
def flip_card():
    data = request.json
    card_id = data['card_id']
    game_state = data['game_state']
    
    # Add card to flipped list if not already flipped or matched
    if card_id not in game_state['flipped'] and card_id not in game_state['matched']:
        game_state['flipped'].append(card_id)
    
    # Check if we have two cards flipped
    if len(game_state['flipped']) == 2:
        card1_id, card2_id = game_state['flipped']
        card1 = next(c for c in game_state['cards'] if c['id'] == card1_id)
        card2 = next(c for c in game_state['cards'] if c['id'] == card2_id)
        
        game_state['moves'] += 1
        
        # Check if cards match
        if card1['symbol'] == card2['symbol']:
            # Match found!
            game_state['matched'].extend(game_state['flipped'])
            game_state['flipped'] = []
            match_result = 'match'
        else:
            # No match
            match_result = 'no_match'
    else:
        match_result = 'continue'
    
    # Check if game is won
    total_cards = len(game_state['cards'])
    game_won = len(game_state['matched']) == total_cards
    
    if game_won:
        end_time = time.time()
        game_time = round(end_time - game_state['start_time'], 1)
        game_state['game_time'] = game_time
    
    return jsonify({
        'game_state': game_state,
        'match_result': match_result,
        'game_won': game_won
    })

@app.route('/clear_flipped', methods=['POST'])
def clear_flipped():
    data = request.json
    game_state = data['game_state']
    game_state['flipped'] = []
    
    return jsonify({'game_state': game_state})

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)