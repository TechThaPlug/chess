# frozen_string_literal: true

require 'spec_helper'
require_relative '../../lib/pieces/pawn'

RSpec.describe Pawn do
  let(:board) { Array.new(8) { Array.new(8) } }

  describe '#symbol' do
    it 'returns the white pawn symbol' do
      expect(described_class.new(:white, [6, 0]).symbol).to eq('♙')
    end

    it 'returns the black pawn symbol' do
      expect(described_class.new(:black, [1, 0]).symbol).to eq('♟')
    end
  end

  describe '#valid_moves' do
    it 'allows a white pawn to move one square forward' do
      pawn = described_class.new(:white, [6, 4])

      expect(pawn.valid_moves(board)).to include([5, 4])
    end

    it 'allows a white pawn to move two squares from its starting position' do
      pawn = described_class.new(:white, [6, 4])

      expect(pawn.valid_moves(board)).to contain_exactly([5, 4], [4, 4])
    end

    it 'allows a black pawn to move forward' do
      pawn = described_class.new(:black, [1, 4])

      expect(pawn.valid_moves(board)).to contain_exactly([2, 4], [3, 4])
    end

    it 'cannot move forward when blocked' do
      pawn = described_class.new(:white, [6, 4])
      board[5][4] = Piece.new(:black, [5, 4])

      expect(pawn.valid_moves(board)).to be_empty
    end

    it 'cannot move two squares when the destination is blocked' do
      pawn = described_class.new(:white, [6, 4])
      board[4][4] = Piece.new(:black, [4, 4])

      expect(pawn.valid_moves(board)).to eq([[5, 4]])
    end

    it 'captures enemy pieces diagonally' do
      pawn = described_class.new(:white, [6, 4])
      board[5][3] = Piece.new(:black, [5, 3])

      expect(pawn.valid_moves(board)).to include([5, 3])
    end

    it 'cannot capture friendly pieces diagonally' do
      pawn = described_class.new(:white, [6, 4])
      board[5][3] = Piece.new(:white, [5, 3])

      expect(pawn.valid_moves(board)).not_to include([5, 3])
    end

    it 'cannot move diagonally into an empty square' do
      pawn = described_class.new(:white, [6, 4])

      expect(pawn.valid_moves(board)).not_to include([5, 3])
    end

    it 'does not allow a pawn that has moved to move two squares' do
      pawn = described_class.new(:white, [6, 4])
      pawn.has_moved = true

      expect(pawn.valid_moves(board)).to eq([[5, 4]])
    end

    it 'does not allow a moved black pawn to move two squares' do
      pawn = described_class.new(:black, [1, 4])
      pawn.has_moved = true

      expect(pawn.valid_moves(board)).to eq([[2, 4]])
    end

    it 'does not allow a pawn away from its starting row to move two squares' do
      pawn = described_class.new(:white, [5, 4])

      expect(pawn.valid_moves(board)).to eq([[4, 4]])
    end

    it 'does not allow a black pawn away from its starting row to move two squares' do
      pawn = described_class.new(:black, [2, 4])

      expect(pawn.valid_moves(board)).to eq([[3, 4]])
    end

    it 'allows a black pawn to capture enemy pieces diagonally' do
      pawn = described_class.new(:black, [3, 4])
      board[4][3] = Piece.new(:white, [4, 3])

      expect(pawn.valid_moves(board)).to include([4, 3])
    end

    it 'does not allow a black pawn to capture friendly pieces diagonally' do
      pawn = described_class.new(:black, [3, 4])
      board[4][3] = Piece.new(:black, [4, 3])

      expect(pawn.valid_moves(board)).not_to include([4, 3])
    end

    it 'does not allow a black pawn to move diagonally into an empty square' do
      pawn = described_class.new(:black, [3, 4])

      expect(pawn.valid_moves(board)).not_to include([4, 3])
    end

    it 'does not allow a black pawn to move forward when blocked' do
      pawn = described_class.new(:black, [2, 4])
      board[3][4] = Piece.new(:white, [3, 4])

      expect(pawn.valid_moves(board)).to be_empty
    end

    it 'does not allow a black pawn to move two square when its destination is blocked' do
      pawn = described_class.new(:black, [1, 4])
      board[3][4] = Piece.new(:white, [3, 4])

      expect(pawn.valid_moves(board)).to eq([[2, 4]])
    end

    it 'does not generate moves beyond the last rank' do
      pawn = described_class.new(:white, [0, 4])

      expect(pawn.valid_moves(board)).to be_empty
    end

    it 'does not generate moves beyond the last rank for a black pawn' do
      pawn = described_class.new(:black, [7, 4])

      expect(pawn.valid_moves(board)).to be_empty
    end
  end
end
