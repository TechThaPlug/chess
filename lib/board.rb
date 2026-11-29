# frozen_string_literal: true

require_relative 'pieces/king'
require_relative 'pieces/queen'
require_relative 'pieces/rook'
require_relative 'pieces/bishop'
require_relative 'pieces/knight'
require_relative 'pieces/pawn'

# Represents the chessboard and manages board state and movement rules.
class Board
  attr_reader :grid

  def initialize(setup: true)
    @grid = Array.new(8) { Array.new(8) }
    @last_move = nil
    setup_pieces if setup
  end

  def setup_pieces
    back_rank = [Rook, Knight, Bishop, Queen, King, Bishop, Knight, Rook]

    back_rank.each_with_index do |piece_class, column|
      @grid[0][column] = piece_class.new(:black, [0, column])
      @grid[7][column] = piece_class.new(:white, [7, column])
      @grid[1][column] = Pawn.new(:black, [1, column])
      @grid[6][column] = Pawn.new(:white, [6, column])
    end
  end

  def piece_at(position)
    return nil unless valid_position?(position)

    row, column = position
    @grid[row][column]
  end

  def move_piece(from, to, promotion: :queen)
    piece = piece_at(from)
    return false unless piece
    return false unless legal_moves(from).include?(to)

    promoted_piece = nil

    if promotion_required?(piece, to)
      promoted_piece = promoted_piece_class(promotion)
      return false unless promoted_piece
    end

    apply_move(piece, from, to, promoted_piece)
    record_last_move(piece, from, to)

    true
  end

  def in_check?(color)
    king = find_king(color)
    return false unless king

    square_attacked?(king.position, opposite_color(color))
  end

  def checkmate?(color)
    in_check?(color) && no_legal_moves?(color)
  end

  def stalemate?(color)
    !in_check?(color) && no_legal_moves?(color)
  end

  def display
    puts
    puts '    a  b  c  d  e  f  g  h'
    puts '  +------------------------+'

    @grid.each_with_index do |row, index|
      puts "#{8 - index} | #{row.map { |piece| piece ? piece.symbol : '.' }.join(' ')} |"
    end

    puts '  +------------------------+'
    puts '    a  b  c  d  e  f  g  h'
    puts
  end

  def to_h
    {
      grid: @grid.map do |row|
        row.map do |piece|
          next nil unless piece

          {
            type: piece.class.name,
            color: piece.color.to_s,
            position: piece.position,
            has_moved: piece.has_moved
          }
        end
      end,
      last_move: @last_move && {
        from: @last_move[:from],
        to: @last_move[:to]
      }
    }
  end

  def self.from_h(data)
    raise ArgumentError, 'Invalid board data' unless data.is_a?(Hash)

    grid_data = data.fetch('grid')
    validate_grid_data!(grid_data)

    board = new(setup: false)
    restore_grid(board, grid_data)
    restore_last_move(board, data['last_move'])

    board
  rescue KeyError, TypeError, NoMethodError
    raise ArgumentError, 'Invalid saved board data'
  end

  def self.validate_grid_data!(grid_data)
    valid = grid_data.is_a?(Array) &&
            grid_data.length == 8 &&
            grid_data.all? { |row| row.is_a?(Array) && row.length == 8 }

    raise ArgumentError, 'Invalid board dimensions' unless valid
  end

  def self.restore_grid(board, grid_data)
    piece_classes = {
      'King' => King,
      'Queen' => Queen,
      'Rook' => Rook,
      'Bishop' => Bishop,
      'Knight' => Knight,
      'Pawn' => Pawn
    }

    grid_data.each_with_index do |row, row_index|
      row.each_with_index do |piece_data, column_index|
        next if piece_data.nil?

        restore_piece(board, piece_data, row_index, column_index, piece_classes)
      end
    end
  end

  def self.restore_piece(board, piece_data, row, column, piece_classes)
    raise ArgumentError, 'Invalid piece data' unless piece_data.is_a?(Hash)

    piece_class = piece_classes[piece_data.fetch('type')]
    color = piece_data.fetch('color').to_sym
    position = piece_data.fetch('position')
    has_moved = piece_data.fetch('has_moved')

    raise ArgumentError, 'Invalid piece type' unless piece_class
    raise ArgumentError, 'Invalid piece color' unless Piece::COLORS.include?(color)
    raise ArgumentError, 'Invalid piece position' unless position == [row, column]
    raise ArgumentError, 'Invalid moved status' unless [true, false].include?(has_moved)

    piece = piece_class.new(color, position)
    piece.has_moved = has_moved
    board.grid[row][column] = piece
  end

  def self.restore_last_move(board, last_move)
    return unless last_move

    from = last_move.fetch('from')
    to = last_move.fetch('to')

    valid = [from, to].all? do |position|
      position.is_a?(Array) &&
        position.length == 2 &&
        position.all? { |coordinate| coordinate.is_a?(Integer) && coordinate.between?(0, 7) }
    end

    raise ArgumentError, 'Invalid last move' unless valid

    piece = board.piece_at(to)
    raise ArgumentError, 'Missing last-moved piece' unless piece

    board.instance_variable_set(
      :@last_move,
      { piece: piece, from: from, to: to }
    )
  end

  private_class_method :validate_grid_data!, :restore_grid, :restore_piece, :restore_last_move

  def legal_moves(position)
    piece = piece_at(position)
    return [] if piece.nil?

    moves = piece.valid_moves(@grid)
    moves += en_passant_moves(piece)
    moves += castling_moves(piece)

    moves.uniq.reject do |destination|
      target = piece_at(destination)

      target.is_a?(King) ||
        leaves_king_in_check?(position, destination, piece.color)
    end
  end

  private

  def apply_move(piece, from, to, promoted_piece)
    en_passant = en_passant_capture?(piece, to)

    @grid[to[0]][to[1]] = promoted_piece ? promoted_piece.new(piece.color, to) : piece
    @grid[from[0]][from[1]] = nil

    @grid[from[0]][to[1]] = nil if en_passant

    move_castling_rook(from, to) if castling_move?(piece, from, to)

    piece.move_to(to)
  end

  def castling_move?(piece, from, to)
    piece.is_a?(King) && (to[1] - from[1]).abs == 2
  end

  def move_castling_rook(from, to)
    rook_from_column = to[1] > from[1] ? 7 : 0
    rook_to_column = to[1] > from[1] ? 5 : 3

    rook = piece_at([from[0], rook_from_column])
    rook_destination = [from[0], rook_to_column]

    @grid[rook_destination[0]][rook_destination[1]] = rook
    @grid[from[0]][rook_from_column] = nil

    rook.move_to(rook_destination)
  end

  def record_last_move(piece, from, to)
    @last_move = {
      piece: piece,
      from: from.dup,
      to: to.dup
    }
  end

  def castling_moves(king)
    return [] unless eligible_to_castle?(king)

    row, = king.position

    castling_options.filter_map do |details|
      castling_destination(king, row, details)
    end
  end

  def eligible_to_castle?(king)
    king.is_a?(King) && !king.has_moved && !in_check?(king.color) &&
      king.position == [king.color == :white ? 7 : 0, 4]
  end

  def castling_options
    [
      { rook_column: 7, empty_columns: [5, 6],
        transit_column: 5, destination_column: 6 },
      { rook_column: 0, empty_columns: [1, 2, 3],
        transit_column: 3, destination_column: 2 }
    ]
  end

  def castling_destination(king, row, details)
    rook = piece_at([row, details[:rook_column]])

    return unless eligible_castling_rook?(rook, king, row, details)
    return unless castling_path_clear?(row, details)
    return unless square_safe_for_king?(king, [row, details[:transit_column]])

    [row, details[:destination_column]]
  end

  def eligible_castling_rook?(rook, king, _row, _details)
    rook.is_a?(Rook) && rook.color == king.color && !rook.has_moved
  end

  def castling_path_clear?(row, details)
    details[:empty_columns].all? do |column_index|
      piece_at([row, column_index]).nil?
    end
  end

  def no_legal_moves?(color)
    @grid.each_with_index.none? do |row, row_index|
      row.each_with_index.any? do |piece, column_index|
        piece && piece.color == color &&
          !legal_moves([row_index, column_index]).empty?
      end
    end
  end

  def square_safe_for_king?(king, destination)
    original_position = king.position.dup
    original_has_moved = king.has_moved

    begin
      @grid[original_position[0]][original_position[1]] = nil
      @grid[destination[0]][destination[1]] = king
      king.move_to(destination)

      !in_check?(king.color)
    ensure
      @grid[destination[0]][destination[1]] = nil
      @grid[original_position[0]][original_position[1]] = king
      king.move_to(original_position)
      king.has_moved = original_has_moved
    end
  end

  def promotion_required?(piece, destination)
    return false unless piece.is_a?(Pawn)

    destination[0] == (piece.color == :white ? 0 : 7)
  end

  def promoted_piece_class(promotion)
    {
      queen: Queen,
      rook: Rook,
      bishop: Bishop,
      knight: Knight
    }[promotion]
  end

  def en_passant_moves(piece)
    return [] unless en_passant_candidate?(piece)
    return [] unless valid_en_passant_capture?(piece)

    target = en_passant_target(piece)
    target ? [target] : []
  end

  def en_passant_capture?(piece, destination)
    en_passant_moves(piece).include?(destination)
  end

  def en_passant_candidate?(piece)
    last_piece = @last_move&.dig(:piece)

    piece.is_a?(Pawn) && last_piece.is_a?(Pawn) &&
      last_piece.color != piece.color
  end

  def valid_en_passant_capture?(piece)
    last_piece = @last_move[:piece]
    from_row, = @last_move[:from]
    to_row, to_column = @last_move[:to]

    expected_start_row = last_piece.color == :white ? 6 : 1
    expected_end_row = last_piece.color == :white ? 4 : 3

    from_row == expected_start_row &&
      to_row == expected_end_row &&
      piece_at([to_row, to_column]).equal?(last_piece) &&
      piece.position[0] == to_row &&
      (piece.position[1] - to_column).abs == 1
  end

  def en_passant_target(piece)
    to_row, to_column = @last_move[:to]
    target_row = to_row + (piece.color == :white ? -1 : 1)
    target = [target_row, to_column]

    return unless target_row.between?(0, 7)
    return unless piece_at(target).nil?

    target
  end

  def valid_position?(position)
    position.is_a?(Array) &&
      position.length == 2 &&
      position.all?(Integer) &&
      position.all? { |coordinate| coordinate.between?(0, 7) }
  end

  def find_king(color)
    @grid.flatten.compact.find do |piece|
      piece.is_a?(King) && piece.color == color
    end
  end

  def opposite_color(color)
    color == :white ? :black : :white
  end

  def square_attacked?(position, by_color)
    @grid.each do |row|
      row.each do |piece|
        next unless piece && piece.color == by_color

        if piece.is_a?(Pawn)
          return true if pawn_attacks?(piece, position)
        elsif piece.valid_moves(@grid).include?(position)
          return true
        end
      end
    end

    false
  end

  def pawn_attacks?(pawn, position)
    direction = pawn.color == :white ? -1 : 1
    row, column = pawn.position
    target_row, target_column = position

    target_row == row + direction &&
      (target_column - column).abs == 1
  end

  def leaves_king_in_check?(from, to, color)
    state = prepare_move_state(from, to)

    begin
      simulate_move(from, to, state)
      in_check?(color)
    ensure
      restore_move_state(from, to, state)
    end
  end

  def prepare_move_state(from, to)
    piece = piece_at(from)
    en_passant = en_passant_capture?(piece, to)
    castling = castling_move?(piece, from, to)
    rook_from = castling ? rook_start_position(from, to) : nil
    rook = piece_at(rook_from) if rook_from

    {
      piece: piece,
      captured: piece_at(to),
      position: piece.position.dup,
      has_moved: piece.has_moved,
      en_passant: en_passant,
      captured_position: en_passant ? [from[0], to[1]] : nil,
      en_passant_captured: en_passant ? piece_at([from[0], to[1]]) : nil,
      castling: castling,
      rook: rook,
      rook_from: rook_from,
      rook_position: rook&.position&.dup,
      rook_has_moved: rook&.has_moved
    }
  end

  def rook_start_position(from, to)
    [from[0], to[1] > from[1] ? 7 : 0]
  end

  def rook_destination_position(from, to)
    [from[0], to[1] > from[1] ? 5 : 3]
  end

  def simulate_move(from, to, state)
    piece = state[:piece]

    @grid[to[0]][to[1]] = piece
    @grid[from[0]][from[1]] = nil

    if state[:en_passant]
      position = state[:captured_position]
      @grid[position[0]][position[1]] = nil
    end

    simulate_castling(from, to, state) if state[:castling]

    piece.move_to(to)
  end

  def simulate_castling(from, to, state)
    rook_destination = rook_destination_position(from, to)

    @grid[rook_destination[0]][rook_destination[1]] = state[:rook]
    @grid[state[:rook_from][0]][state[:rook_from][1]] = nil
    state[:rook].move_to(rook_destination)
  end

  def restore_move_state(from, to, state)
    restore_piece_state(from, to, state)
    restore_en_passant_state(state) if state[:en_passant]
    restore_castling_state(from, to, state) if state[:castling]
  end

  def restore_piece_state(from, to, state)
    piece = state[:piece]

    @grid[from[0]][from[1]] = piece
    @grid[to[0]][to[1]] = state[:captured]

    piece.move_to(state[:position])
    piece.has_moved = state[:has_moved]
  end

  def restore_en_passant_state(state)
    position = state[:captured_position]
    @grid[position[0]][position[1]] = state[:en_passant_captured]
  end

  def restore_castling_state(from, to, state)
    rook = state[:rook]
    rook_from = state[:rook_from]
    rook_destination = rook_destination_position(from, to)

    @grid[rook_destination[0]][rook_destination[1]] = nil
    @grid[rook_from[0]][rook_from[1]] = rook

    rook.move_to(state[:rook_position])
    rook.has_moved = state[:rook_has_moved]
  end
end
