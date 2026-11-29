# frozen_string_literal: true

require 'spec_helper'
require_relative '../../lib/pieces/queen'

RSpec.describe Queen do
  subject(:queen) { described_class.new(:white, [4, 4]) }

  let(:board) { Array.new(8) { Array.new(8) } }

  describe '#symbol' do
    it 'returns the white queen symbol' do
      expect(queen.symbol).to eq('♕')
    end
  end

  describe '#valid_moves' do
    it 'returns all twenty-seven moves from the center' do
      expect(queen.valid_moves(board)).to contain_exactly(
        [3, 3], [2, 2], [1, 1], [0, 0],
        [3, 4], [2, 4], [1, 4], [0, 4],
        [3, 5], [2, 6], [1, 7],
        [4, 3], [4, 2], [4, 1], [4, 0],
        [4, 5], [4, 6], [4, 7],
        [5, 3], [6, 2], [7, 1],
        [5, 4], [6, 4], [7, 4],
        [5, 5], [6, 6], [7, 7]
      )
    end

    it 'cannot move through friendly pieces' do
      board[3][3] = Piece.new(:white, [3, 3])

      expect(queen.valid_moves(board)).not_to include([2, 2])
    end

    it 'can capture enemy pieces but cannot move beyond them' do
      board[3][3] = Piece.new(:black, [3, 3])

      moves = queen.valid_moves(board)

      expect(moves).to include([3, 3])
      expect(moves).not_to include([2, 2])
    end
  end
end
