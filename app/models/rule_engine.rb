require_relative "application"

class RuleEngine
  def initialize(players)
    @players = players
  end

  def any_player_wins?
    # Logic to determine if any player has won the game
  end

  def dealer_has_blackjack?
    dealer = @players.find { |player| player.is_a?(Dealer) }
    return false unless dealer

    dealer.hand_value == 21
  end

  def dealer_wins?
    dealer = @players.find { |player| player.is_a?(Dealer) }
    return false unless dealer

    dealer_value = dealer.hand_value
    return false if dealer_value > 21

    @players.each do |player|
      next if player == dealer
      return false if player.hand_value == 21
    end

    true
  end
end
