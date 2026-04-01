//
//  GameBoardView.swift
//  bloka
//
//  Created by Ruba Alghamdi on 13/10/1447 AH.
//

import SwiftUI

struct GameBoardView: View {
    let board: GameBoard
    let theme: GameTheme
    let preview: BoardPreview?
    let onTapCell: (_ row: Int, _ col: Int) -> Void

    // Must mirror GameView’s constants for consistent drag/drop math
    private let boardOuterPadding: CGFloat = 6
    private let cellSpacing: CGFloat = 4

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            let contentWidth = size.width - boardOuterPadding * 2
            let contentHeight = size.height - boardOuterPadding * 2

            let totalHSpacing = CGFloat(GameBoard.cols - 1) * cellSpacing
            let totalVSpacing = CGFloat(GameBoard.rows - 1) * cellSpacing

            let cellWidth = (contentWidth - totalHSpacing) / CGFloat(GameBoard.cols)
            let cellHeight = (contentHeight - totalVSpacing) / CGFloat(GameBoard.rows)
            let cellSize = min(cellWidth, cellHeight)

            // Compute actual grid size used (center in available area)
            let gridWidth = CGFloat(GameBoard.cols) * cellSize + totalHSpacing
            let gridHeight = CGFloat(GameBoard.rows) * cellSize + totalVSpacing

            ZStack {
                // Board frame/background
                RoundedRectangle(cornerRadius: 16)
                    .stroke(theme.boardStrokeColor, lineWidth: 2)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.systemBackground).opacity(0.35))
                    )
                    .frame(width: gridWidth + boardOuterPadding * 2,
                           height: gridHeight + boardOuterPadding * 2)
                    .position(x: size.width / 2, y: size.height / 2)

                // Grid cells
                VStack(spacing: cellSpacing) {
                    ForEach(0..<GameBoard.rows, id: \.self) { row in
                        HStack(spacing: cellSpacing) {
                            ForEach(0..<GameBoard.cols, id: \.self) { col in
                                let isFilled = board.cells[row][col].isFilled
                                let hasGem = board.cells[row][col].hasGem
                                let inPreview = isCellInPreview(row: row, col: col)
                                let previewValid = preview?.isValid ?? false

                                ZStack {
                                    RoundedRectangle(cornerRadius: 6)
                                        .stroke(theme.emptyCellStrokeColor, lineWidth: 1)

                                    // Filled cell
                                    if isFilled {
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(theme.filledCellColor)
                                    }

                                    // Preview overlay
                                    if inPreview && !isFilled {
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(previewValid ? theme.filledCellColor.opacity(0.4)
                                                               : Color.red.opacity(0.35))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 6)
                                                    .stroke(previewValid ? theme.filledCellColor.opacity(0.8)
                                                                         : Color.red.opacity(0.8), lineWidth: 1.5)
                                            )
                                    }

                                    // Gem indicator
                                    if hasGem {
                                        Image(systemName: "diamond.fill")
                                            .font(.system(size: max(10, cellSize * 0.35), weight: .semibold))
                                            .foregroundColor(.yellow)
                                    }
                                }
                                .frame(width: cellSize, height: cellSize)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    onTapCell(row, col)
                                }
                            }
                        }
                    }
                }
                // Center the grid inside the board frame with outer padding
                .frame(width: gridWidth, height: gridHeight)
                .position(x: size.width / 2, y: size.height / 2)
            }
        }
    }

    private func isCellInPreview(row: Int, col: Int) -> Bool {
        guard let preview else { return false }
        let startRow = preview.startRow
        let startCol = preview.startCol
        let shape = preview.shape

        for r in 0..<shape.count {
            for c in 0..<shape[r].count {
                guard shape[r][c] == 1 else { continue }
                if startRow + r == row && startCol + c == col {
                    return true
                }
            }
        }
        return false
    }
}

#Preview {
    GameBoardView(
        board: {
            var b = GameBoard()
            b.cells[2][2].isFilled = true
            b.cells[2][3].isFilled = true
            b.cells[4][5].hasGem = true
            return b
        }(),
        theme: .purpleStart,
        preview: BoardPreview(startRow: 1, startCol: 1, shape: [[1, 1], [1, 0]], isValid: true),
        onTapCell: { _, _ in }
    )
    .frame(height: 360)
    .padding()
    .background(GameTheme.purpleStart.backgroundColor.ignoresSafeArea())
}
