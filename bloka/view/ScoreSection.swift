//
//  ScoreSection.swift
//  bloka
//
//  Created by Ruba Alghamdi on 13/10/1447 AH.
//

import SwiftUI

struct ScoreSection: View {
    let score: Int
    let gems: Int
    let mode: GameMode

    var body: some View {
        HStack(spacing: 12) {
            // Score card
            HStack(spacing: 8) {
                Image(systemName: "crown.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.primary)
                Text("\(score)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(.secondarySystemBackground))
            )

            Spacer()

            // Gems card (only in gems mode)
            if mode == .gems {
                HStack(spacing: 8) {
                    Image(systemName: "diamond.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.primary)
                    Text("\(gems)")
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .foregroundColor(.primary)
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 14)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color(.secondarySystemBackground))
                )
            }
        }
        .padding(.horizontal)
    }
}

#Preview {
    ZStack {
        GameTheme.purpleStart.backgroundColor.ignoresSafeArea()
        VStack(spacing: 20) {
            ScoreSection(score: 123, gems: 7, mode: .normal)
            ScoreSection(score: 456, gems: 12, mode: .gems)
        }
        .padding(.top, 40)
    }
}
