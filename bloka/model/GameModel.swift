//
//  GameModel.swift
//  bloka
//
//  Created by Ruba Alghamdi on 13/10/1447 AH.
//

import SwiftUI

// MARK: - Game Mode

enum GameMode: String {
    case normal
    case twist
    case gems
    
    /// Used when saving best scores
    var bestScoreKey: String {
        switch self {
        case .normal: return "bestScore.normal"
        case .twist: return "bestScore.twist"
        case .gems: return "bestScore.gems"
        }
    }
}

// MARK: - Position

struct CellPosition: Hashable {
    let row: Int
    let col: Int
}

// MARK: - Board Cell

struct BoardCell {
    var isFilled: Bool = false
    var hasGem: Bool = false
}

// MARK: - Board

struct GameBoard {
    static let rows = 8
    static let cols = 8
    
    var cells: [[BoardCell]]
    
    init() {
        cells = Array(
            repeating: Array(
                repeating: BoardCell(),
                count: GameBoard.cols
            ),
            count: GameBoard.rows
        )
    }
}

// MARK: - Block

struct Block {
    var shape: [[Int]]
    var gemPositions: [CellPosition] = []
    
    /// Number of filled squares in this block
    var filledCellCount: Int {
        shape.flatMap { $0 }.filter { $0 == 1 }.count
    }
}

// MARK: - Theme

struct GameTheme {
    let backgroundColor: Color
    let boardStrokeColor: Color
    let emptyCellStrokeColor: Color
    let filledCellColor: Color
    let trayFilledCellColor: Color
    let trayStrokeColor: Color
}

extension GameTheme {
    static let purpleStart = GameTheme(
        backgroundColor: Color(red: 0.90, green: 0.87, blue: 0.97),
        boardStrokeColor: Color.purple.opacity(0.45),
        emptyCellStrokeColor: Color.purple.opacity(0.22),
        filledCellColor: Color.purple.opacity(0.75),
        trayFilledCellColor: Color.purple.opacity(0.75),
        trayStrokeColor: Color.purple.opacity(0.35)
    )
    
    static let pinkTheme = GameTheme(
        backgroundColor: Color(red: 0.97, green: 0.82, blue: 0.84),
        boardStrokeColor: Color.pink.opacity(0.55),
        emptyCellStrokeColor: Color.pink.opacity(0.35),
        filledCellColor: Color.red.opacity(0.55),
        trayFilledCellColor: Color.red.opacity(0.55),
        trayStrokeColor: Color.pink.opacity(0.55)
    )
    
    static let blueTheme = GameTheme(
        backgroundColor: Color(red: 0.83, green: 0.90, blue: 0.98),
        boardStrokeColor: Color.blue.opacity(0.50),
        emptyCellStrokeColor: Color.blue.opacity(0.30),
        filledCellColor: Color.blue.opacity(0.70),
        trayFilledCellColor: Color.blue.opacity(0.70),
        trayStrokeColor: Color.blue.opacity(0.50)
    )
    
    static let clearedBoardTheme = blueTheme
}
