//
//  GameView.swift
//  bloka
//
//  Created by Ruba Alghamdi on 13/10/1447 AH.
//

import SwiftUI

struct GameView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: GameViewModel
    
    // Drag state
    @GestureState private var dragLocation: CGPoint? = nil
    @State private var isDragging = false
    @State private var draggingIndex: Int? = nil
    @State private var boardFrame: CGRect = .zero
    @State private var preview: BoardPreview? = nil
    
    // Track tray block frames (in gameSpace) and finger->center offset
    @State private var trayBlockFrames: [Int: CGRect] = [:]
    @State private var dragOffsetToCenter: CGSize? = nil
    
    // Layout constants mirroring GameBoardView
    private let boardOuterPadding: CGFloat = 6
    private let cellSpacing: CGFloat = 4
    
    // Named coordinate space to keep everything consistent
    private let coordSpaceName = "gameSpace"
    
    init(mode: GameMode) {
        _viewModel = StateObject(wrappedValue: GameViewModel(mode: mode))
    }
    
    var body: some View {
        ZStack {
            viewModel.currentTheme.backgroundColor
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                GameTopBar(
                    bestScore: viewModel.bestScore,
                    onBack: { dismiss() },
                    onPause: {
                        print("Pause tapped")
                    }
                )
                .padding(.horizontal)
                
                ScoreSection(
                    score: viewModel.score,
                    gems: viewModel.gemsCollected,
                    mode: viewModel.mode
                )
                
                GeometryReader { geo in
                    let size = geo.size
                    GameBoardView(
                        board: viewModel.board,
                        theme: viewModel.currentTheme,
                        preview: preview
                    ) { row, col in
                        viewModel.placeSelectedBlock(at: row, startCol: col)
                    }
                    .background(
                        GeometryReader { bgGeo in
                            Color.clear
                                .onAppear {
                                    boardFrame = bgGeo.frame(in: .named(coordSpaceName))
                                }
                                .onChange(of: bgGeo.frame(in: .named(coordSpaceName))) { _, newValue in
                                    boardFrame = newValue
                                }
                        }
                    )
                    .frame(width: size.width, height: size.height, alignment: .center)
                }
                .frame(height: 360)
                
                Spacer()
                
                if viewModel.mode == .twist {
                    Button {
                        viewModel.rotateSelectedBlock()
                        updatePreviewForCurrentDrag()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 34, weight: .regular))
                            .foregroundColor(.black)
                    }
                }
                
                // Tray with drag support
                HStack(alignment: .center, spacing: 24) {
                    ForEach(Array(viewModel.currentBlocks.enumerated()), id: \.offset) { index, block in
                        BlockView(
                            block: block,
                            theme: viewModel.currentTheme,
                            isSelected: viewModel.selectedBlockIndex == index
                        ) {
                            viewModel.selectBlock(at: index)
                        }
                        .background(
                            // Measure each BlockView frame in the same named space
                            GeometryReader { geo in
                                Color.clear
                                    .onAppear {
                                        let f = geo.frame(in: .named(coordSpaceName))
                                        trayBlockFrames[index] = f
                                    }
                                    .onChange(of: geo.frame(in: .named(coordSpaceName))) { _, newValue in
                                        trayBlockFrames[index] = newValue
                                    }
                            }
                        )
                        .contentShape(Rectangle())
                        .highPriorityGesture(
                            DragGesture(minimumDistance: 0, coordinateSpace: .named(coordSpaceName))
                                .updating($dragLocation) { value, state, _ in
                                    state = value.location // now in named space
                                }
                                .onChanged { value in
                                    if draggingIndex == nil {
                                        draggingIndex = index
                                        viewModel.selectBlock(at: index)
                                        isDragging = true
                                        
                                        // Compute offset so active point = block center
                                        if let frame = trayBlockFrames[index] {
                                            let center = CGPoint(x: frame.midX, y: frame.midY)
                                            let dx = center.x - value.location.x
                                            let dy = center.y - value.location.y
                                            dragOffsetToCenter = CGSize(width: dx, height: dy)
                                        } else {
                                            dragOffsetToCenter = .zero
                                        }
                                    }
                                    
                                    let adjustedPoint = adjustedDragPoint(from: value.location)
                                    updatePreview(pointInGameSpace: adjustedPoint)
                                }
                                .onEnded { value in
                                    defer {
                                        isDragging = false
                                        draggingIndex = nil
                                        preview = nil
                                        dragOffsetToCenter = nil
                                    }
                                    
                                    let adjustedPoint = adjustedDragPoint(from: value.location)
                                    guard let drop = dropCell(pointInGameSpace: adjustedPoint) else { return }
                                    guard let selected = viewModel.selectedBlockIndex else { return }
                                    
                                    let block = viewModel.currentBlocks[selected]
                                    let can = viewModel.canPlace(block, at: CellPosition(row: drop.row, col: drop.col))
                                    if can {
                                        viewModel.placeSelectedBlock(at: drop.row, startCol: drop.col)
                                    }
                                }
                        )
                    }
                }
                .padding(.bottom, 24)
                .transaction { $0.animation = nil } // avoid implicit animations during drag
            }
            .padding(.top)
        }
        .toolbar(.hidden, for: .navigationBar) // no nav bar to intercept
        .coordinateSpace(name: coordSpaceName) // define the named coordinate space
        .onChange(of: dragLocation) { _, newLocation in
            guard isDragging, let point = newLocation else { return }
            let adjustedPoint = adjustedDragPoint(from: point)
            updatePreview(pointInGameSpace: adjustedPoint)
        }
    }
    
    // MARK: - Drag helpers
    
    // Adjust a finger location to the block's center using the stored offset
    private func adjustedDragPoint(from fingerPoint: CGPoint) -> CGPoint {
        if let off = dragOffsetToCenter {
            return CGPoint(x: fingerPoint.x + off.width, y: fingerPoint.y + off.height)
        } else {
            return fingerPoint
        }
    }
    
    private func updatePreview(pointInGameSpace: CGPoint) {
        guard let drop = dropCell(pointInGameSpace: pointInGameSpace),
              let selected = viewModel.selectedBlockIndex else {
            if preview != nil { preview = nil }
            return
        }
        
        let block = viewModel.currentBlocks[selected]
        let can = viewModel.canPlace(block, at: CellPosition(row: drop.row, col: drop.col))
        let newPreview = BoardPreview(startRow: drop.row, startCol: drop.col, shape: block.shape, isValid: can)
        if preview?.startRow != newPreview.startRow ||
            preview?.startCol != newPreview.startCol ||
            preview?.isValid != newPreview.isValid ||
            preview?.shape.count != newPreview.shape.count {
            preview = newPreview
        }
    }
    
    private func updatePreviewForCurrentDrag() {
        preview = nil
    }
    
    private func dropCell(pointInGameSpace: CGPoint) -> (row: Int, col: Int)? {
        guard boardFrame.contains(pointInGameSpace) else { return nil }
        
        let contentOriginX = boardFrame.minX + boardOuterPadding
        let contentOriginY = boardFrame.minY + boardOuterPadding
        let contentWidth = boardFrame.width - boardOuterPadding * 2
        let contentHeight = boardFrame.height - boardOuterPadding * 2
        
        let totalHSpacing = CGFloat(GameBoard.cols - 1) * cellSpacing
        let totalVSpacing = CGFloat(GameBoard.rows - 1) * cellSpacing
        
        let cellWidth = (contentWidth - totalHSpacing) / CGFloat(GameBoard.cols)
        let cellHeight = (contentHeight - totalVSpacing) / CGFloat(GameBoard.rows)
        let cellSize = min(cellWidth, cellHeight)
        
        let localX = pointInGameSpace.x - contentOriginX
        let localY = pointInGameSpace.y - contentOriginY
        
        let colFloat = localX / (cellSize + cellSpacing)
        let rowFloat = localY / (cellSize + cellSpacing)
        
        var col = Int(floor(colFloat))
        var row = Int(floor(rowFloat))
        
        if col < 0 || row < 0 || col >= GameBoard.cols || row >= GameBoard.rows {
            return nil
        }
        
        let cellOriginX = CGFloat(col) * (cellSize + cellSpacing)
        let cellOriginY = CGFloat(row) * (cellSize + cellSpacing)
        let withinCellX = localX >= cellOriginX && localX <= cellOriginX + cellSize
        let withinCellY = localY >= cellOriginY && localY <= cellOriginY + cellSize
        
        guard withinCellX && withinCellY else { return nil }
        
        return (row, col)
    }
}

#Preview {
    GameView(mode: .normal)
}

