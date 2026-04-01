//
//  HomeModel.swift
//  bloka
//
//  Created by Ruba Alghamdi on 13/10/1447 AH.
//

import SwiftUI

struct HomeMode: Identifiable, Equatable, Hashable {
    let id = UUID()
    let title: String
    let best: Int
    let color: Color
    let gameMode: GameMode
}
