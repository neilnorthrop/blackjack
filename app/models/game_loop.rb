require_relative "application"

class GameLoop
  def initialize(players)
    @running = false
    @playing_round = false
    @deck = Deck.new
    @players = players || []
    @winning_player = nil
  end

  def start
    raise "Game is already running" if @running
    raise "No players in the game" if @players.empty?

    add_dealer unless @players.any? { |player| player.is_a?(Dealer) }
    ensure_dealer_is_last_player
    deal_initial_cards(2) # Deal 2 cards to each player at the start

    while any_unset_ace_values
      set_ace_values
    end

    @running = true
    while @running && !any_player_wins? && !dealer_has_blackjack?
      ConsoleDecorator.print_line("Starting a new round...")
      sleep 2
      update
      render
      stop

      ConsoleDecorator.print_line("Final hands:")
      @players.each do |player|
        ConsoleDecorator.print_line("#{player.name}: #{player.show_hand.join(', ')}")
      end
      ConsoleDecorator.print_line("Winner is #{@winning_player.name}!")
      ConsoleDecorator.print_line("Game over. Thanks for playing!")
      10.times do
        ConsoleDecorator.print(".")
        sleep 1
      end
    end
  end

  def stop
    @running = false
  end

  def add_player(player)
    @players << player
  end

  def add_dealer
    add_player(Dealer.new)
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

  def any_unset_ace_values
    @any_unset_ace_values ||= @players.any? { |player| player.ace_in_hand? && player.ace_value_unset? }
  end

  def set_ace_values
    @players.each do |player|
      next unless player.hand.any?(&:ace?)

      set_ace_values_for_player(player)
    end
  end

  def set_ace_values_for_player(player)
    player.hand.each do |card|
      next unless card.ace? && card.ace_value.nil?

      if player.is_a?(Dealer)
        player.adjust_ace_values_for_dealer
      else
        ConsoleDecorator.print_line("#{player.name}, you have an Ace (#{card}) and your other cards are: #{(player.show_hand - [ card ]).join(', ')}")
        input = ConsoleDecorator.print_and_get_input("Choose its value - (1 or 11): ")
        ace_value = input.strip.to_i
        until [ 1, 11 ].include?(ace_value)
          input = ConsoleDecorator.print_and_get_input("Invalid value. Please choose 1 or 11 for your Ace (#{card}): ")
          ace_value = input.strip.to_i
        end
        card.manually_set_ace_value(ace_value)
      end
    end
  end

  def determine_winner
    @players.sample # Placeholder logic for determining the winner
  end

  def ensure_dealer_is_last_player
    return if @players[-1]&.name == "Dealer"

    dealer = @players.find { |p| p.name == "Dealer" }
    @players.delete(dealer)
    @players << dealer
  end

  def any_player_wins?
    @winning_player = RuleEngine.new(@players).any_player_wins?
    # Logic to determine if any player has won the game
    [ true, false, false, false, false, false ].shuffle.sample # Placeholder logic
  end

  def dealer_has_blackjack?
    RuleEngine.new(@players).dealer_has_blackjack?
  end

  def dealers_turn
    ConsoleDecorator.clear_screen
    dealer = @players.find { |player| player.is_a?(Dealer) }
    return unless dealer
    ConsoleDecorator.print_line("Dealer's turn:")
    sleep 1
    ConsoleDecorator.print_line_spacer
    sleep 1
    ConsoleDecorator.print_line("Dealer's hand: #{dealer.show_hand.join(', ')}")
    sleep 1
    ConsoleDecorator.print_line("Hand value: #{dealer.hand_value}")
    sleep 1


    while dealer.hand_value < 17
      card = @deck.draw_card
      if card
        dealer.receive_card(card)
        ConsoleDecorator.print_line("Dealer hits and receives #{card}.")
        sleep 5
      else
        ConsoleDecorator.print_line("No more cards in the deck for the dealer.")
        sleep 5
        return
      end
    end

    if dealer.hand_value > 21
      ConsoleDecorator.print_line("Dealer busts with hand value #{dealer.hand_value}!")
      sleep 5
      return
    end

    ConsoleDecorator.print_line("Dealer stands with hand value #{dealer.hand_value}.")
    sleep 5
  end

  def update
    # Game of blackjack
    # Logic for player turns, dealer actions, and determining winners goes here
    @players.each do |player|
      if player.is_a?(Dealer)
        dealers_turn
        next
      end

      player_turn = true
      ConsoleDecorator.clear_screen
      ConsoleDecorator.print_line("#{player.name}'s turn:")
      ConsoleDecorator.print_line_spacer
      while player_turn
        set_ace_values_for_player(player) if player.ace_in_hand? && player.ace_value_unset?
        ConsoleDecorator.print_line("#{player.name}'s hand: #{player.show_hand.join(', ')}")
        ConsoleDecorator.print_line("Hand value: #{player.hand_value}")

        if player.busted?
          ConsoleDecorator.print_line("#{player.name} has busted!")
          player_turn = false
          next
        elsif player.blackjack?
          ConsoleDecorator.print_line("#{player.name} has blackjack!")
          player_turn = false
          next
        end

        input = ConsoleDecorator.print_and_get_input("Type your action - (hit or stand): ")
        # Player's turn logic goes here
        # For example, player can choose to hit or stand
        player_action = PlayerAction.new(input.strip.downcase)
        if player_action.hit?
          card = @deck.draw_card
          if card
            player.receive_card(card)
            ConsoleDecorator.print_line("#{player.name} hits and receives #{card}.")
          else
            ConsoleDecorator.print_line("No more cards in the deck.")
          end
        elsif player_action.stand?
          ConsoleDecorator.print_line("#{player.name} stands.")
          player_turn = false
          next
        else
          ConsoleDecorator.print_line("Invalid action. Please enter 'hit' or 'stand'.")
        end
      end
      next
    end
  end

  def render
    # Rendering logic goes here
  end
end
