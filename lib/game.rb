# frozen_string_literal: true

require 'json'
require_relative 'board'

# Manage a chess game between two players.
class Game
  SAVE_FILE = 'chess_save.json'
  PLAYERS = %i[white black].freeze

  attr_reader :board, :current_player

  def initialize(board: Board.new, current_player: :white)
    raise ArgumentError, 'Invalid player' unless PLAYERS.include?(current_player)

    @board = board
    @current_player = current_player
  end

  def play_move(from, to, promotion: :queen)
    piece = board.piece_at(from)

    return false unless piece && piece.color == current_player
    return false unless board.move_piece(from, to, promotion: promotion)

    switch_player
    true
  end

  def finished?
    board.checkmate?(current_player) || board.stalemate?(current_player)
  end

  def winner
    return nil unless board.checkmate?(current_player)

    current_player == :white ? :black : :white
  end

  def save(path = SAVE_FILE)
    data = {
      version: 1,
      current_player: current_player.to_s,
      board: board.to_h
    }

    File.open(path, 'w', 0o600) do |file|
      file.write(JSON.pretty_generate(data))
    end

    true
  end

  def self.load(path = SAVE_FILE)
    data = JSON.parse(File.read(path))

    raise ArgumentError, 'Unsupported save version' unless data['version'] == 1

    player = data.fetch('current_player').to_sym
    raise ArgumentError, 'Invalid saved player' unless PLAYERS.include?(player)

    new(
      board: Board.from_h(data.fetch('board')),
      current_player: player
    )
  rescue JSON::ParserError, KeyError
    raise ArgumentError, 'Invalid save file'
  end

  def play
    loop do
      board.display

      if board.checkmate?(current_player)
        puts "Checkmate! #{winner.capitalize} wins!"
        break
      end

      if board.stalemate?(current_player)
        puts 'Stalemate! The game is a draw.'
        break
      end

      puts "#{current_player.capitalize} to move."
      puts 'Enter a move (e2 e4), save, load, or quit:'

      input = gets
      break unless input

      command = input.strip.downcase

      case command
      when 'save'
        save
        puts 'Game saved.'
      when 'load'
        begin
          loaded = self.class.load
          @board = loaded.board
          @current_player = loaded.current_player
          puts 'Game loaded.'
        rescue Errno::ENOENT, ArgumentError
          puts 'Could not load saved game.'
        end
      when 'quit'
        puts 'Thanks for playing!'
        break
      else
        process_input(command)
      end
    end
  end

  private

  def switch_player
    @current_player = current_player == :white ? :black : :white
  end

  def process_input(input)
    match = input.match(/\A([a-h][1-8])\s+([a-h][1-8])(?:\s+([qrbn]))?\z/)

    unless match
      puts 'Invalid input. Example: e2 e4'
      return
    end

    from = algebraic_to_position(match[1])
    to = algebraic_to_position(match[2])
    promotion = (match[3] || 'q').to_sym

    if play_move(from, to, promotion: promotion)
      puts 'Move accepted.'
      puts 'Check!' if board.in_check?(current_player)
    else
      puts 'Illegal move. Try again.'
    end
  end

  def algebraic_to_position(square)
    [8 - square[1].to_i, square[0].ord - 'a'.ord]
  end
end
