class GameLooop
  def initialize(deck = Deck.new, players = [])
    @running = false
    @playing_round = false
    @deck = deck
    @players = players
  end

  def start
    raise "Game is already running" if @running
    raise "No players in the game" if @players.empty?

    ensure_dealer_is_last_player
    deal_initial_cards(2) # Deal 2 cards to each player at the start

    @running = true
    while @running
      update
      render
    end
  end

  def stop
    @running = false
  end

  def add_player(player)
    @players << player
  end

  def add_dealer
    add_player(Player.new("Dealer"))
  end

  def remove_player(player)
    @players.delete(player)
  end

  def reset_game
    @deck.reshuffle
    @players.each(&:clear_hand)
  end

  def deal_initial_cards(cards_per_player)
    @players.each do |player|
      cards_per_player.times do
        card = @deck.draw_card
        player.receive_card(card) if card
      end
    end
  end

  private

  def ensure_dealer_is_last_player
    dealer = @players.find { |p| p.name == "Dealer" }
    unless dealer
      add_dealer
    else
      @players.delete(dealer)
      @players << dealer
    end
  end

  def any_player_wins?
    # Logic to determine if any player has won the game
    false
  end

  def update
    # Game of blackjack
    # Logic for player turns, dealer actions, and determining winners goes here
    
    # Determine if the game should continue or stop
    @running = false if any_player_wins?
    @playing_round = true
    while @playing_round
      @players.each do |player|
        # Player's turn logic goes here
        # For example, player can choose to hit or stand
      end

      # Dealer's turn logic goes here
      # For example, dealer hits until reaching a certain score

      # Check for round end conditions
      @playing_round = false # Set to false to end the round after one iteration for now
    end
  end

  def render
    # Rendering logic goes here
  end
end