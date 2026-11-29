# frozen_string_literal: true

require 'spec_helper'
require_relative '../../lib/pieces/bishop'

RSpec.describe Bishop do
  subject(:bishop) { described_class.new(:white, [4, 4]) }

  let(:board) { Array.new(8) { Array.new(8) } }

  describe '#symbol' do
    it 'returns the white bishop symbol' do
      expect(bishop.symbol).to eq('♗')
    end
  end

  describe '#valid_moves' do
    it 'returns all thirteen diagonal moves from the center' do
      expect(bishop.valid_moves(board)).to contain_exactly([3, 3], [2, 2], [1, 1], [0, 0], [3, 5], [2, 6], [1, 7],
                                                           [5, 3], [6, 2], [7, 1], [5, 5], [6, 6], [7, 7])
    end

    it 'cannot move through friendly pieces' do
      board[3][3] = Piece.new(:white, [3, 3])

      expect(bishop.valid_moves(board)).not_to include([2, 2])
    end

    it 'can capture enemy pieces but cannot move beyond them' do
      board[3][3] = Piece.new(:black, [3, 3])

      moves = bishop.valid_moves(board)

      expect(moves).to include([3, 3])
      expect(moves).not_to include([2, 2])
    end

    it 'does not move horizontally or vertically' do
      expect(bishop.valid_moves(board)).not_to include(
        [4, 3], [4, 5], [3, 4], [5, 4]
      )
    end
  end
end
