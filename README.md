# VingtEtUn — Blackjack in Rails 8

Web-based blackjack built with Rails 8.1, Ruby 3, and PostgreSQL. The game deals two cards to each player, keeps one dealer card face-down, and follows standard rules from bicyclecards.com: players hit/stand, dealer hits until 17+, blackjack on an Ace + 10-value opening hand. (ASSUMPTION: no splitting, doubling, or insurance in this implementation.)

## Stack
- Ruby 3.x
- Rails 8.1.x
- PostgreSQL 17.x
- Importmap + default Rails assets

## Setup
1) Install Ruby and bundler, then install gems:
```bash
bundle install
```
2) Create and migrate the database:
```bash
bin/rails db:create
bin/rails db:migrate
```
3) Start the server:
```bash
bin/rails server
```
Visit http://localhost:3000 to start a new game.

## Gameplay
- Start a game, enter one or more player names (or use Random Name).
- Each player and the dealer receive two cards (dealer keeps the first card face-down).
- On your turn, use Hit or Stand. Reaching 21 forces a stand; busting ends your hand.
- Splits: if your opening two cards match in rank, Split to create two hands (auto-draw one card to each new hand). Turns advance across split hands.
- Double: on your first decision with two cards, Double draws exactly one card and forces a stand.
- Insurance: when the dealer shows an Ace, choose Insurance once; if the dealer has blackjack the insurance marks a win, otherwise a loss.
- When all players finish, the dealer reveals the hole card and hits until 17+. Results are shown per player (win/lose/push/blackjack/bust). Use “Play Again” to restart with the same players.
- Player actions are submitted via POST endpoints (hit/stand/double/split/insurance); the page reload shows updated state and results.

## Tests
Run the test suite with:
```bash
bin/rails test
```
