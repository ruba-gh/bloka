//
//  HomeViewModel.swift
//  bloka
//
//  Created by Ruba Alghamdi on 13/10/1447 AH.
//

import SwiftUI
import Combine

final class HomeViewModel: ObservableObject {
    @Published var modes: [HomeMode] = []
    @Published var currentTheme: GameTheme = .purpleStart
    @Published var isSoundOn: Bool
    
    private let soundKey = "sound.isOn"
    
    init() {
        // Load persisted sound setting (default to true if not set)
        if UserDefaults.standard.object(forKey: soundKey) == nil {
            UserDefaults.standard.set(true, forKey: soundKey)
        }
        self.isSoundOn = UserDefaults.standard.bool(forKey: soundKey)
        
        loadModes()
    }
    
    func loadModes() {
        modes = [
            HomeMode(
                title: "Normal",
                best: bestScore(for: .normal),
                color: Color(red: 0.69, green: 0.62, blue: 0.93),
                gameMode: .normal
            ),
            HomeMode(
                title: "Twist",
                best: bestScore(for: .twist),
                color: Color(red: 0.53, green: 0.44, blue: 0.95),
                gameMode: .twist
            ),
            HomeMode(
                title: "Gems",
                best: bestScore(for: .gems),
                color: Color(red: 0.39, green: 0.26, blue: 0.94),
                gameMode: .gems
            )
        ]
    }
    
    func bestScore(for mode: GameMode) -> Int {
        UserDefaults.standard.integer(forKey: mode.bestScoreKey)
    }
    
    func shopTapped() {
        print("Shop tapped")
    }
    
    func soundTapped() {
        isSoundOn.toggle()
        UserDefaults.standard.set(isSoundOn, forKey: soundKey)
        print("Sound is now \(isSoundOn ? "ON" : "OFF")")
        // If you have a sound manager, propagate the setting there as well.
        // SoundManager.shared.isEnabled = isSoundOn
    }
    
    func modeTapped(_ mode: HomeMode) {
        print("\(mode.title) tapped")
    }
}

