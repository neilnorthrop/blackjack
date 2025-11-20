class GameEngine
  INITIAL_HAND_SIZE = 2
  DEALER_STAND_THRESHOLD = 17

  class << self
    def start_game!(player_names:)
      new(Game.new).start!(player_names)
    end

    def hit!(game)
      new(game).hit!
    end

    def stand!(game)
      new(game).stand!
    end

    def double!(game)
      new(game).double!
    end

    def split!(game)
      new(game).split!
    end

    def insure!(game)
      new(game).insure!
    end

    def restart!(game)
      player_names = Array(game.players).map do |player|
        player["split"] ? player["pre_split_name"] : player["name"]
      end.uniq
      new(game).start!(player_names)
    end

    def action_permissions(game)
      new(game).send(:action_permissions)
    end

    def hand_value(cards)
      compute_hand_value(cards)
    end

    def blackjack?(cards)
      hand_value(cards) == 21 && Array(cards).compact.size == INITIAL_HAND_SIZE
    end

    def bust?(cards)
      hand_value(cards) > 21
    end

    private

    def compute_hand_value(cards)
      values = Array(cards).map { |card| card_value(card) }
      total = values.sum
      ace_count = Array(cards).count { |card| card.present? && card["rank"] == "Ace" }

      while total > 21 && ace_count.positive?
        total -= 10
        ace_count -= 1
      end

      total
    end

    def card_value(card)
      return 0 if card.blank?

      case card["rank"]
      when "Ace" then 11
      when "King", "Queen", "Jack" then 10
      else card["rank"].to_i
      end
    end
  end

  def initialize(game)
    @game = game
  end

  def start!(player_names)
    names = sanitize_player_names(player_names)
    deck = build_shuffled_deck

    players = names.map { |name| build_player(name) }
    dealer_hand = draw_initial_dealer_hand(deck)
    players.each do |player|
      INITIAL_HAND_SIZE.times do
        card = draw_card(deck:, hidden: false)
        player["hand"] << card if card
      end
      player["status"] = blackjack?(player["hand"]) ? "blackjack" : "playing"
    end

    @game.assign_attributes(
      state: "player_turn",
      active_player_index: next_active_player_index(players),
      players: players,
      dealer_hand: dealer_hand,
      deck: deck,
      result_summary: nil
    )

    advance_state!
    @game.save!
    @game
  end

  def hit!
    return @game unless @game.state == "player_turn"

    player = current_player
    return @game unless player

    card = draw_card(deck: @game.deck, hidden: false)
    return @game unless card

    player["hand"] << card
    hand_total = hand_value(player["hand"])
    player["status"] = if bust?(player["hand"])
                         "bust"
    elsif blackjack?(player["hand"])
                         "blackjack"
    elsif hand_total == 21
                         "stood"
    else
                         "playing"
    end

    advance_state!
    @game.save!
    @game
  end

  def stand!
    return @game unless @game.state == "player_turn"

    player = current_player
    return @game unless player

    player["status"] = "stood"
    advance_state!
    @game.save!
    @game
  end

  def double!
    return @game unless @game.state == "player_turn"

    player = current_player
    return @game unless player && can_double?(player)

    player["doubled"] = true
    card = draw_card(deck: @game.deck, hidden: false)
    player["hand"] << card if card
    hand_total = hand_value(player["hand"])
    player["status"] = if bust?(player["hand"])
                         "bust"
    elsif hand_total >= 21
                         "stood"
    else
                         "stood"
    end

    advance_state!
    @game.save!
    @game
  end

  def split!
    return @game unless @game.state == "player_turn"

    player = current_player
    return @game unless player && can_split?(player)

    card_a, card_b = player["hand"]
    index = @game.active_player_index
    @game.players.delete_at(index)

    first = build_split_hand(player, card_a, suffix: "A")
    second = build_split_hand(player, card_b, suffix: "B")

    @game.players.insert(index, first, second)
    @game.active_player_index = index

    advance_state!(stay: true)
    @game.save!
    @game
  end

  def insure!
    return @game unless @game.state == "player_turn"

    player = current_player
    return @game unless player && can_insure?(player)

    player["insured"] = true
    @game.save!
    @game
  end

  private

  def action_permissions(player = current_player)
    return default_permissions unless actionable_player?(player)

    {
      hit: true,
      stand: true,
      double: can_double?(player),
      split: can_split?(player),
      insurance: can_insure?(player)
    }
  end

  def current_player
    return if @game.active_player_index.nil?

    @game.players[@game.active_player_index]
  end

  def advance_state!(stay: false)
    @game.active_player_index = stay ? @game.active_player_index : next_active_player_index(@game.players)
    return play_dealer_turn! if @game.active_player_index.nil? && @game.state != "finished"

    @game.state = "player_turn"
  end

  def play_dealer_turn!
    reveal_dealer_hand!
    @game.state = "dealer_turn"

    dealer_total = hand_value(@game.dealer_hand)
    while dealer_total < DEALER_STAND_THRESHOLD
      card = draw_card(deck: @game.deck, hidden: false)
      break unless card

      @game.dealer_hand << card
      dealer_total = hand_value(@game.dealer_hand)
    end

    finalize_results!(dealer_total)
    @game.save!
  end

  def finalize_results!(dealer_total)
    dealer_bust = dealer_total > 21
    dealer_blackjack = blackjack?(@game.dealer_hand)
    summary = []

    @game.players.each do |player|
      result = result_for_player(player, dealer_total, dealer_bust, dealer_blackjack)
      player["result"] = result
      insurance_suffix = insurance_summary(player, dealer_blackjack)
      double_suffix = player["doubled"] ? " (double)" : ""
      summary << "#{player['name']}: #{result}#{double_suffix}#{insurance_suffix}"
    end

    @game.state = "finished"
    @game.active_player_index = nil
    @game.result_summary = summary.join(", ")
  end

  def result_for_player(player, dealer_total, dealer_bust, dealer_blackjack)
    player_total = hand_value(player["hand"])
    player_blackjack = player["status"] == "blackjack"
    return "bust" if player["status"] == "bust"
    return "blackjack" if player_blackjack && !dealer_blackjack
    return "push" if player_blackjack && dealer_blackjack

    if dealer_bust
      "win"
    else
      return "push" if player_total == dealer_total

      player_total > dealer_total ? "win" : "lose"
    end
  end

  def build_shuffled_deck
    Deck.new.default_deck.map(&:to_h)
  end

  def draw_card(deck:, hidden: false)
    card_data = deck.shift
    return nil if card_data.nil?

    card_data["hidden"] = hidden
    card_data
  end

  def can_split?(player)
    player_cards = player["hand"]
    return false unless player_cards.is_a?(Array)

    player["status"] == "playing" &&
      player_cards.size == 2 &&
      player_cards.first["rank"] == player_cards.last["rank"]
  end

  def can_double?(player)
    hand = player["hand"]
    return false unless hand.is_a?(Array)

    player["status"] == "playing" &&
      hand.size == 2 &&
      !player["doubled"]
  end

  def can_insure?(player)
    hand = player["hand"]
    return false unless hand.is_a?(Array)

    player["status"] == "playing" &&
      !player["insured"] &&
      dealer_showing_ace?
  end

  def default_permissions
    { hit: false, stand: false, double: false, split: false, insurance: false }
  end

  def actionable_player?(player)
    @game.state == "player_turn" && player.present? && player["status"] == "playing"
  end

  def build_split_hand(player, initial_card, suffix:)
    extra_card = draw_card(deck: @game.deck, hidden: false)

    {
      "name" => "#{player['name']} (#{suffix})",
      "hand" => [ initial_card, extra_card ].compact,
      "status" => "playing",
      "result" => nil,
      "doubled" => false,
      "insured" => player["insured"],
      "insurance_result" => nil,
      "split" => true,
      "pre_split_name" => player["name"]
    }
  end

  def dealer_showing_ace?
    @game.dealer_hand.any? { |card| !card["hidden"] && card["rank"] == "Ace" }
  end

  def draw_initial_dealer_hand(deck)
    INITIAL_HAND_SIZE.times.map { |index| draw_card(deck:, hidden: index.zero?) }.compact
  end

  def build_player(name)
    {
      "name" => name,
      "hand" => [],
      "status" => "playing",
      "result" => nil,
      "doubled" => false,
      "insured" => false,
      "insurance_result" => nil
    }
  end

  def next_active_player_index(players)
    players.find_index { |player| player["status"] == "playing" }
  end

  def sanitize_player_names(names)
    deduped = Array(names).map { |name| name.to_s.strip }.reject(&:blank?).uniq
    return [ "Player 1" ] if deduped.empty?

    deduped
  end

  def reveal_dealer_hand!
    @game.dealer_hand.each { |card| card["hidden"] = false }
  end

  def insurance_summary(player, dealer_blackjack)
    return "" unless player["insured"]

    if dealer_blackjack
      player["insurance_result"] = "win"
      " (insurance win)"
    else
      player["insurance_result"] = "lose"
      " (insurance lose)"
    end
  end

  def hand_value(cards)
    self.class.hand_value(cards)
  end

  def blackjack?(cards)
    self.class.blackjack?(cards)
  end

  def bust?(cards)
    self.class.bust?(cards)
  end
end
