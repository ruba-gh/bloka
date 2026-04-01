//
//  HomeComponents.swift
//  bloka
//
//  Created by Ruba Alghamdi on 13/10/1447 AH.
//

import SwiftUI

struct HomeTopBar: View {
    let onShopTapped: () -> Void
    let onSoundTapped: () -> Void
    let isSoundOn: Bool
    
    var body: some View {
        HStack {
            Button(action: onShopTapped) {
                Image(systemName: "cart.fill")
                    .font(.system(size: 28))
                    .foregroundColor(.black)
            }
            
            Spacer()
            
            Button(action: onSoundTapped) {
                Image(systemName: isSoundOn ? "speaker.fill" : "speaker.slash.fill")
                    .font(.system(size: 28))
                    .foregroundColor(.black)
            }
        }
    }
}

struct ModeCard: View {
    let mode: HomeMode
    let onTap: () -> Void
    
    var body: some View {
        HStack {
            Text(mode.title)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(.black)
            
            Spacer()
            
            HStack(spacing: 10) {
                Image(systemName: "crown.fill")
                    .font(.system(size: 22))
                    .foregroundColor(.black)
                
                Text("\(mode.best)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.black)
            }
        }
        .padding(.horizontal, 26)
        .frame(maxWidth: .infinity)
        .frame(height: 110)
        .background(
            RoundedRectangle(cornerRadius: 26)
                .fill(mode.color)
        )
        // Make the whole card tappable without being a Button itself,
        // so it plays well when wrapped in a Button in parent.
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
    }
}

