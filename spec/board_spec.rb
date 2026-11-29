# frozen_string_literal: true

require 'spec_helper'
require_relative '../lib/board'

RSpec.describe Board do
  subject(:board) { described_class.new }

  describe '#initialize' do
    it 'creates an 8 by 8 board' do
      expect(board.grid.size).to eq(8)
      expect(board.grid.all? { |row| row.size == 8 }).to be true
    end

    it 'places 32 pieces on the board' do
      pieces = board.grid.flatten.compact

      expect(pieces.size).to eq(32)
    end
  end

  describe '#piece_at' do
    it 'returns the piece at a position' do
      expect(board.piece_at([7, 4])).to be_a(King)
    end

    it 'returns nil for an empty square' do
      expect(board.piece_at([4, 4])).to be_nil
    end

    it 'returns nil for an invalid position' do
      expect(board.piece_at([8, 8])).to be_nil
    end
  end

  describe '#in_check?' do
    it 'detects when the king is under attack' do
      position = described_class.new(setup: false)
      position.grid[7][4] = King.new(:white, [7, 4])
      position.grid[0][0] = King.new(:black, [0, 0])
      position.grid[0][4] = Rook.new(:black, [0, 4])

      expect(position.in_check?(:white)).to be true
    end

    it 'returns false when the king is safe' do
      expect(board.in_check?(:white)).to be false
    end

    it 'detects a black pawn attacking an empty square occupied by the white king' do
      position = described_class.new(setup: false)
      position.grid[7][0] = King.new(:white, [7, 0])
      position.grid[0][0] = King.new(:black, [0, 0])
      position.grid[6][1] = Pawn.new(:black, [6, 1])

      expect(position.in_check?(:white)).to be true
    end

    it 'detects a white pawn attacking an empty square occupied by the black king' do
      position = described_class.new(setup: false)
      position.grid[0][0] = King.new(:black, [0, 0])
      position.grid[7][7] = King.new(:white, [7, 7])
      position.grid[1][1] = Pawn.new(:white, [1, 1])

      expect(position.in_check?(:black)).to be true
    end
  end

  describe '#legal_moves edges cases' do
    it 'does not allow a move that exposes its king to check' do
      position = described_class.new(setup: false)
      position.grid[7][4] = King.new(:white, [7, 4])
      position.grid[6][4] = Rook.new(:white, [6, 4])
      position.grid[0][4] = Rook.new(:black, [0, 4])
      position.grid[0][0] = King.new(:black, [0, 0])

      expect(position.legal_moves([6, 4])).not_to include([6, 3])
    end
  end

  describe '#checkmate?' do
    it 'detects checkmate' do
      position = described_class.new(setup: false)
      position.grid[0][0] = King.new(:black, [0, 0])
      position.grid[2][2] = King.new(:white, [2, 2])
      position.grid[1][1] = Queen.new(:white, [1, 1])

      expect(position.checkmate?(:black)).to be true
    end
  end

  describe '#stalemate?' do
    it 'detects stalemate' do
      position = described_class.new(setup: false)
      position.grid[0][0] = King.new(:black, [0, 0])
      position.grid[2][2] = King.new(:white, [2, 2])
      position.grid[1][2] = Queen.new(:white, [1, 2])

      expect(position.stalemate?(:black)).to be true
    end
  end

  describe '#legal_moves' do
    it 'preserves a piece position and has_moved state during move validation' do
      position = described_class.new(setup: false)
      position.grid[7][4] = King.new(:white, [7, 4])
      position.grid[0][0] = King.new(:black, [0, 0])
      position.grid[6][3] = Rook.new(:white, [6, 3])

      rook = position.piece_at([6, 3])

      position.legal_moves([6, 3])

      expect(rook.position).to eq([6, 3])
      expect(rook.has_moved).to be false
      expect(position.piece_at([6, 3])).to equal(rook)
    end
  end

  describe '#move_piece' do
    it 'moves a piece to an empty square' do
      expect(board.move_piece([6, 4], [4, 4])).to be true
      expect(board.piece_at([6, 4])).to be_nil
      expect(board.piece_at([4, 4])).to be_a(Pawn)
    end

    it 'updates the piece position' do
      board.move_piece([6, 4], [4, 4])

      expect(board.piece_at([4, 4]).position).to eq([4, 4])
    end

    it 'does not move a missing piece' do
      expect(board.move_piece([4, 4], [3, 4])).to be false
    end

    it 'does not move a piece outside the board' do
      expect(board.move_piece([6, 4], [8, 4])).to be false
    end

    it 'does not move onto a friendly piece' do
      expect(board.move_piece([6, 4], [7, 4])).to be false
    end
  end

  describe '#move_piece promotion' do
    let(:position) { described_class.new(setup: false) }

    before do
      position.grid[7][4] = King.new(:white, [7, 4])
      position.grid[0][4] = King.new(:black, [0, 4])
      position.grid[1][0] = Pawn.new(:white, [1, 0])
    end

    it 'promotes a white pawn to a queen by default' do
      expect(position.move_piece([1, 0], [0, 0])).to be true
      expect(position.piece_at([0, 0])).to be_a(Queen)
    end

    it 'promotes a white pawn to a rook' do
      expect(position.move_piece([1, 0], [0, 0], promotion: :rook)).to be true
      expect(position.piece_at([0, 0])).to be_a(Rook)
    end

    it 'promotes a white pawn to a bishop' do
      expect(position.move_piece([1, 0], [0, 0], promotion: :bishop)).to be true
      expect(position.piece_at([0, 0])).to be_a(Bishop)
    end

    it 'promotes a white pawn to a knight' do
      expect(position.move_piece([1, 0], [0, 0], promotion: :knight)).to be true
      expect(position.piece_at([0, 0])).to be_a(Knight)
    end

    it 'promotes a black pawn to a queen' do
      position.grid[1][0] = nil
      position.grid[6][1] = Pawn.new(:black, [6, 1])

      expect(position.move_piece([6, 1], [7, 1])).to be true
      expect(position.piece_at([7, 1])).to be_a(Queen)
      expect(position.piece_at([7, 1]).color).to eq(:black)
    end

    it 'rejects an invalid promotion choice' do
      expect(position.move_piece([1, 0], [0, 0], promotion: :king)).to be false
      expect(position.piece_at([1, 0])).to be_a(Pawn)
      expect(position.piece_at([0, 0])).to be_nil
    end
  end

  describe 'en passant' do
    let(:board) { described_class.new(setup: false) }

    before do
      board.grid[7][4] = King.new(:white, [7, 4])
      board.grid[0][4] = King.new(:black, [0, 4])
    end

    it 'allows a white pawn to capture en passant' do
      board.grid[3][4] = Pawn.new(:white, [3, 4])
      board.grid[1][3] = Pawn.new(:black, [1, 3])

      expect(board.move_piece([1, 3], [3, 3])).to be true
      expect(board.legal_moves([3, 4])).to include([2, 3])

      expect(board.move_piece([3, 4], [2, 3])).to be true
      expect(board.piece_at([2, 3])).to be_a(Pawn)
      expect(board.piece_at([3, 3])).to be_nil
    end

    it 'allows a black pawn to capture en passant' do
      board.grid[4][4] = Pawn.new(:black, [4, 4])
      board.grid[6][3] = Pawn.new(:white, [6, 3])

      expect(board.move_piece([6, 3], [4, 3])).to be true
      expect(board.legal_moves([4, 4])).to include([5, 3])

      expect(board.move_piece([4, 4], [5, 3])).to be true
      expect(board.piece_at([5, 3])).to be_a(Pawn)
      expect(board.piece_at([4, 3])).to be_nil
    end

    it 'does not allow en passant after another move' do
      board.grid[3][4] = Pawn.new(:white, [3, 4])
      board.grid[1][3] = Pawn.new(:black, [1, 3])

      board.move_piece([1, 3], [3, 3])
      board.move_piece([7, 4], [7, 5])

      expect(board.legal_moves([3, 4])).not_to include([2, 3])
    end

    it 'does not allow en passant when it exposes the king to check' do
      board.grid[7][4] = nil
      board.grid[3][0] = King.new(:white, [3, 0])
      board.grid[3][1] = Pawn.new(:white, [3, 1])
      board.grid[1][2] = Pawn.new(:black, [1, 2])
      board.grid[3][7] = Rook.new(:black, [3, 7])
      board.grid[0][7] = King.new(:black, [0, 7])

      expect(board.move_piece([1, 2], [3, 2])).to be true

      expect(board.legal_moves([3, 1])).not_to include([2, 2])
    end
  end

  describe 'castling' do
    let(:board) { described_class.new(setup: false) }

    before do
      board.grid[7][4] = King.new(:white, [7, 4])
      board.grid[0][4] = King.new(:black, [0, 4])
      board.grid[7][0] = Rook.new(:white, [7, 0])
      board.grid[7][7] = Rook.new(:white, [7, 7])
      board.grid[0][0] = Rook.new(:black, [0, 0])
      board.grid[0][7] = Rook.new(:black, [0, 7])
    end

    it 'allows white kingside castling and moves the rook' do
      expect(board.legal_moves([7, 4])).to include([7, 6])

      expect(board.move_piece([7, 4], [7, 6])).to be true
      expect(board.piece_at([7, 6])).to be_a(King)
      expect(board.piece_at([7, 5])).to be_a(Rook)
      expect(board.piece_at([7, 7])).to be_nil
    end

    it 'allows white queenside castling and moves the rook' do
      expect(board.move_piece([7, 4], [7, 2])).to be true
      expect(board.piece_at([7, 2])).to be_a(King)
      expect(board.piece_at([7, 3])).to be_a(Rook)
      expect(board.piece_at([7, 0])).to be_nil
    end

    it 'allows black kingside castling' do
      expect(board.move_piece([0, 4], [0, 6])).to be true
      expect(board.piece_at([0, 6])).to be_a(King)
      expect(board.piece_at([0, 5])).to be_a(Rook)
    end

    it 'allows black queenside castling' do
      expect(board.move_piece([0, 4], [0, 2])).to be true
      expect(board.piece_at([0, 2])).to be_a(King)
      expect(board.piece_at([0, 3])).to be_a(Rook)
    end

    it 'does not allow castling when the king has moved' do
      board.piece_at([7, 4]).move_to([7, 4])

      expect(board.legal_moves([7, 4])).not_to include([7, 6], [7, 2])
    end

    it 'does not allow castling when the rook has moved' do
      board.piece_at([7, 7]).move_to([7, 7])

      expect(board.legal_moves([7, 4])).not_to include([7, 6])
    end

    it 'does not allow castling when the path is blocked' do
      board.grid[7][5] = Knight.new(:white, [7, 5])

      expect(board.legal_moves([7, 4])).not_to include([7, 6])
    end

    it 'does not allow castling while the king is in check' do
      board.grid[0][4] = Rook.new(:black, [0, 4])

      expect(board.legal_moves([7, 4])).not_to include([7, 6], [7, 2])
    end

    it 'does not allow castling through an attacked square' do
      board.grid[0][5] = Rook.new(:black, [0, 5])

      expect(board.legal_moves([7, 4])).not_to include([7, 6])
    end
  end
end
