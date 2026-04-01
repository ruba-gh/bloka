//
//  GameViewModel.swift
//  bloka
//
//  Created by Ruba Alghamdi on 13/10/1447 AH.
//

import SwiftUI
import Combine

final class GameViewModel: ObservableObject {
    
    @Published var board = GameBoard()
    @Published var currentBlocks: [Block] = []
    @Published var selectedBlockIndex: Int? = nil
    @Published var currentTheme: GameTheme = .purpleStart
    @Published var score: Int = 0
    @Published var bestScore: Int = 0
    @Published var crowns: Int = 566678
    @Published var gemsCollected: Int = 0
    @Published var isGameOver: Bool = false
    
    let mode: GameMode
    
    init(mode: GameMode) {
        self.mode = mode
        self.bestScore = UserDefaults.standard.integer(forKey: mode.bestScoreKey)
        
        generateBlocks()
        
        if mode == .gems {
            spawnRandomGemsOnBoard(count: 3)
            addGemsToBlocks()
        }
    }
    
    // MARK: - Block Library
    
    private let allShapes: [[[Int]]] = [
        [[1]],
        [[1, 1]],
        [[1, 1], [1, 1]],
        [[1, 1, 1]],
        [[1, 0], [1, 1]],
        [[0, 1], [1, 1]],
        [[1, 1, 1], [0, 1, 0]],
        [[1, 0], [1, 0], [1, 1]]
    ]
    
    // MARK: - Create Blocks
    
    func generateBlocks() {
        currentBlocks = (0..<3).map { _ in
            let randomShape = allShapes.randomElement() ?? [[1]]
            return Block(shape: randomShape)
        }
        
        if mode == .gems {
            addGemsToBlocks()
        }
    }
    
    // MARK: - Selection
    
    func selectBlock(at index: Int) {
        guard currentBlocks.indices.contains(index) else { return }
        selectedBlockIndex = index
    }
    
    // MARK: - Rotate
    
    func rotateSelectedBlock() {
        guard mode == .twist else { return }
        guard let index = selectedBlockIndex else { return }
        
        let oldBlock = currentBlocks[index]
        let rotatedShape = rotate(matrix: oldBlock.shape)
        currentBlocks[index].shape = rotatedShape
        
        // Keep gem logic simple after rotation
        if mode == .gems {
            currentBlocks[index].gemPositions = []
            addGemToBlock(at: index)
        }
    }
    
    private func rotate(matrix: [[Int]]) -> [[Int]] {
        guard !matrix.isEmpty else { return matrix }
        
        let rowCount = matrix.count
        let colCount = matrix[0].count
        
        var rotated = Array(
            repeating: Array(repeating: 0, count: rowCount),
            count: colCount
        )
        
        for row in 0..<rowCount {
            for col in 0..<colCount {
                rotated[col][rowCount - 1 - row] = matrix[row][col]
            }
        }
        
        return rotated
    }
    
    // MARK: - Place Block
    
    func placeSelectedBlock(at startRow: Int, startCol: Int) {
        guard let blockIndex = selectedBlockIndex else { return }
        
        let block = currentBlocks[blockIndex]
        let position = CellPosition(row: startRow, col: startCol)
        
        guard canPlace(block, at: position) else { return }
        
        place(block, at: position)
        
        currentBlocks.remove(at: blockIndex)
        selectedBlockIndex = nil
        
        if currentBlocks.isEmpty {
            generateBlocks()
        }
        
        checkGameOver()
    }
    
    func canPlace(_ block: Block, at position: CellPosition) -> Bool {
        for row in 0..<block.shape.count {
            for col in 0..<block.shape[row].count {
                guard block.shape[row][col] == 1 else { continue }
                
                let boardRow = position.row + row
                let boardCol = position.col + col
                
                if boardRow >= GameBoard.rows || boardCol >= GameBoard.cols {
                    return false
                }
                
                if board.cells[boardRow][boardCol].isFilled {
                    return false
                }
            }
        }
        
        return true
    }
    
    private func place(_ block: Block, at position: CellPosition) {
        var placedCellsCount = 0
        
        for row in 0..<block.shape.count {
            for col in 0..<block.shape[row].count {
                guard block.shape[row][col] == 1 else { continue }
                
                let boardRow = position.row + row
                let boardCol = position.col + col
                
                board.cells[boardRow][boardCol].isFilled = true
                placedCellsCount += 1
                
                let localPosition = CellPosition(row: row, col: col)
                if block.gemPositions.contains(localPosition) {
                    board.cells[boardRow][boardCol].hasGem = true
                }
            }
        }
        
        // Base score from block size
        addScore(placedCellsCount)
        
        clearCompletedLines()
    }
    
    // MARK: - Clear Lines
    
    private func clearCompletedLines() {
        var rowsToClear: [Int] = []
        var colsToClear: [Int] = []
        
        for row in 0..<GameBoard.rows {
            let isFullRow = board.cells[row].allSatisfy { $0.isFilled }
            if isFullRow {
                rowsToClear.append(row)
            }
        }
        
        for col in 0..<GameBoard.cols {
            var isFullColumn = true
            
            for row in 0..<GameBoard.rows {
                if !board.cells[row][col].isFilled {
                    isFullColumn = false
                    break
                }
            }
            
            if isFullColumn {
                colsToClear.append(col)
            }
        }
        
        var gemsFromClear = 0
        
        for row in rowsToClear {
            for col in 0..<GameBoard.cols {
                if board.cells[row][col].hasGem {
                    gemsFromClear += 1
                }
                
                board.cells[row][col].isFilled = false
                board.cells[row][col].hasGem = false
            }
        }
        
        for col in colsToClear {
            for row in 0..<GameBoard.rows {
                if board.cells[row][col].hasGem {
                    gemsFromClear += 1
                }
                
                board.cells[row][col].isFilled = false
                board.cells[row][col].hasGem = false
            }
        }
        
        let totalLinesCleared = rowsToClear.count + colsToClear.count
        
        guard totalLinesCleared > 0 else { return }
        
        gemsCollected += gemsFromClear
        
        // Reward more when clearing more lines at once
        let lineClearPoints: Int
        switch totalLinesCleared {
        case 1:
            lineClearPoints = 10
        case 2:
            lineClearPoints = 25
        case 3:
            lineClearPoints = 45
        default:
            lineClearPoints = totalLinesCleared * 20
        }
        
        addScore(lineClearPoints)
        
        // Extra reward in gems mode
        if mode == .gems && gemsFromClear > 0 {
            addScore(gemsFromClear * 15)
        }
        
        updateThemeIfBoardWasCleared()
    }
    
    // MARK: - Score Helpers
    
    private func addScore(_ points: Int) {
        score += points
        
        if score > bestScore {
            bestScore = score
            UserDefaults.standard.set(bestScore, forKey: mode.bestScoreKey)
        }
    }
    
    // MARK: - Theme
    
    private func updateThemeIfBoardWasCleared() {
        if isBoardEmpty() {
            currentTheme = .clearedBoardTheme
        } else {
            currentTheme = .purpleStart
        }
    }
    
    private func isBoardEmpty() -> Bool {
        for row in board.cells {
            for cell in row {
                if cell.isFilled {
                    return false
                }
            }
        }
        return true
    }
    
    // MARK: - Gems
    
    private func spawnRandomGemsOnBoard(count: Int) {
        guard mode == .gems else { return }
        
        var placed = 0
        
        while placed < count {
            let randomRow = Int.random(in: 0..<GameBoard.rows)
            let randomCol = Int.random(in: 0..<GameBoard.cols)
            
            if !board.cells[randomRow][randomCol].isFilled &&
                !board.cells[randomRow][randomCol].hasGem {
                board.cells[randomRow][randomCol].hasGem = true
                placed += 1
            }
        }
    }
    
    private func addGemsToBlocks() {
        guard mode == .gems else { return }
        
        for index in currentBlocks.indices {
            addGemToBlock(at: index)
        }
    }
    
    private func addGemToBlock(at index: Int) {
        guard currentBlocks.indices.contains(index) else { return }
        
        let block = currentBlocks[index]
        var filledPositions: [CellPosition] = []
        
        for row in 0..<block.shape.count {
            for col in 0..<block.shape[row].count {
                if block.shape[row][col] == 1 {
                    filledPositions.append(CellPosition(row: row, col: col))
                }
            }
        }
        
        if let randomGemSpot = filledPositions.randomElement() {
            currentBlocks[index].gemPositions = [randomGemSpot]
        }
    }
    
    // MARK: - Game Over
    
    func checkGameOver() {
        for block in currentBlocks {
            for row in 0..<GameBoard.rows {
                for col in 0..<GameBoard.cols {
                    if canPlace(block, at: CellPosition(row: row, col: col)) {
                        isGameOver = false
                        return
                    }
                }
            }
        }
        
        isGameOver = true
        print("Game Over")
    }
}

