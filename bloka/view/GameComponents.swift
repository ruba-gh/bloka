//
//  GameComponents.swift
//  bloka
//
//  Created by Ruba Alghamdi on 13/10/1447 AH.
//

import SwiftUI

// ... keep existing code above unchanged ...

struct BlockView: View {
    let block: Block
    let theme: GameTheme
    let isSelected: Bool
    let onTap: () -> Void

    private func blockPixelSize(for block: Block) -> CGSize {
        let rows = block.shape.count
        let cols = block.shape.map { $0.count }.max() ?? 0

        let width = CGFloat(cols) * TrayCellSize
            + CGFloat(max(cols - 1, 0)) * TrayCellSpacing
            + 2 * TrayBlockPadding

        let height = CGFloat(rows) * TrayCellSize
            + CGFloat(max(rows - 1, 0)) * TrayCellSpacing
            + 2 * TrayBlockPadding

        return CGSize(width: width, height: height)
    }

    var body: some View {
        let size = blockPixelSize(for: block)

        VStack(spacing: TrayCellSpacing) {
            ForEach(0..<block.shape.count, id: \.self) { row in
                HStack(spacing: TrayCellSpacing) {
                    ForEach(0..<block.shape[row].count, id: \.self) { col in
                        let isFilled = block.shape[row][col] == 1
                        let hasGem = block.gemPositions.contains(CellPosition(row: row, col: col))

                        MiniBlockCellView(
                            isFilled: isFilled,
                            hasGem: hasGem,
                            theme: theme
                        )
                        .frame(width: TrayCellSize, height: TrayCellSize) // square cell
                    }
                }
            }
        }
        .padding(TrayBlockPadding)
        .frame(width: size.width, height: size.height) // explicit, prevents stretch
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
    }
}

struct MiniBlockCellView: View {
    let isFilled: Bool
    let hasGem: Bool
    let theme: GameTheme

    var body: some View {
        ZStack {
            // Base stroke for empty cell outline
            RoundedRectangle(cornerRadius: 6)
                .stroke(theme.trayStrokeColor, lineWidth: 1)

            // Filled background for cells that are part of the block
            if isFilled {
                RoundedRectangle(cornerRadius: 6)
                    .fill(theme.trayFilledCellColor)
            }

            // Gem indicator if present
            if hasGem {
                Image(systemName: "diamond.fill")
                    .font(.system(size: max(8, TrayCellSize * 0.5), weight: .semibold))
                    .foregroundColor(.yellow)
            }
        }
        .contentShape(Rectangle())
    }
}
