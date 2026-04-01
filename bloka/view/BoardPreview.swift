//
//  BoardPreview.swift
//  bloka
//
//  Created by Ruba Alghamdi on 13/10/1447 AH.
//

import Foundation

struct BoardPreview: Equatable {
    let startRow: Int
    let startCol: Int
    let shape: [[Int]]
    let isValid: Bool
}
