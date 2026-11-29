# frozen_string_literal: true

require_relative '../piece'

# Represents a pawn and its movement and capture rules.
class Pawn < Piece
  def symbol
    color == :white ? '♙' : '♟'
  end

  def valid_moves(board)
    moves = []
    direction = color == :white ? -1 : 1
    start_row = color == :white ? 6 : 1

    row, column = position
    next_row = row + direction

    return moves unless inside_board?(next_row, column)

    if board[next_row][column].nil?
      moves << [next_row, column]

      double_row = row + (direction * 2)

      moves << [double_row, column] if row == start_row && !has_moved && board[double_row][column].nil?
    end

    [-1, 1].each do |column_offset|
      target_column = column + column_offset

      next unless inside_board?(next_row, target_column)

      target = board[next_row][target_column]
      moves << [next_row, target_column] if enemy?(target)
    end

    moves
  end
end
