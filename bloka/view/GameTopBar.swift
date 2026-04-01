//
//  GameTopBar.swift
//  bloka
//
//  Created by Ruba Alghamdi on 13/10/1447 AH.
//

import SwiftUI

struct GameTopBar: View {
    let bestScore: Int
    let onBack: () -> Void
    let onPause: () -> Void

    var body: some View {
        HStack {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.primary)
                    .padding(8)
                    .background(
                        Circle()
                            .fill(Color(.systemBackground).opacity(0.6))
                    )
            }

            Spacer()

            VStack(spacing: 2) {
                Text("Best")
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundColor(.secondary)
                Text("\(bestScore)")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
            }

            Spacer()

            Button(action: onPause) {
                Image(systemName: "pause.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.primary)
                    .padding(8)
                    .background(
                        Circle()
                            .fill(Color(.systemBackground).opacity(0.6))
                    )
            }
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    ZStack {
        GameTheme.purpleStart.backgroundColor.ignoresSafeArea()
        GameTopBar(
            bestScore: 1234,
            onBack: {},
            onPause: {}
        )
        .padding(.horizontal)
    }
}
