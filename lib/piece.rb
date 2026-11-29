# frozen_string_literal: true

# Provide shared behavior for all chess pieces.
class Piece
  COLORS = %i[white black].freeze
  BOARD_SIZE = 8

  attr_reader :color, :position
  attr_accessor :has_moved

  def initialize(color, position)
    raise ArgumentError, 'Invalid piece color' unless COLORS.include?(color)

    validate_position(position)

    @color = color
    @position = position
    @has_moved = false
  end

  def friendly?(piece)
    !piece.nil? && piece.color == color
  end

  def enemy?(piece)
    !piece.nil? && piece.color != color
  end

  def inside_board?(row, column)
    row.between?(0, BOARD_SIZE - 1) &&
      column.between?(0, BOARD_SIZE - 1)
  end

  def move_to(position)
    validate_position(position)

    @position = position
    @has_moved = true
  end

  def symbol
    raise NotImplementedError, 'Subclasses must implement #symbol'
  end

  def valid_moves(_board)
    raise NotImplementedError, 'Subclasses must implement #valid_moves'
  end

  private

  def validate_position(position)
    valid = position.is_a?(Array) &&
            position.length == 2 &&
            position.all?(Integer) &&
            position.all? { |coordinate| coordinate.between?(0, BOARD_SIZE - 1) }

    raise ArgumentError, 'Invalid board position' unless valid
  end
end
