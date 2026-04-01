//
//  HomeView.swift
//  bloka
//
//  Created by Ruba Alghamdi on 12/10/1447 AH.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var selectedMode: HomeMode?
    @State private var isShowingShopSheet = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                viewModel.currentTheme.backgroundColor
                    .ignoresSafeArea()
                
                VStack {
                    HomeTopBar(
                        onShopTapped: {
                            viewModel.shopTapped()
                            isShowingShopSheet = true
                        },
                        onSoundTapped: viewModel.soundTapped,
                        isSoundOn: viewModel.isSoundOn
                    )
                    
                    Spacer()
                        .frame(height: 180)
                    
                    VStack(spacing: 10) {
                        ForEach(viewModel.modes) { mode in
                            Button {
                                print("Tapped mode:", mode.title)
                                selectedMode = mode
                                print("selectedMode set to:", selectedMode?.title ?? "nil")
                            } label: {
                                // Also let the card trigger the same navigation when tapped.
                                ModeCard(mode: mode) {
                                    print("ModeCard tapped:", mode.title)
                                    selectedMode = mode
                                    print("selectedMode set to (from card):", selectedMode?.title ?? "nil")
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 28)
                .padding(.top, 24)
            }
            // This pushes to the correct GameView based on the selected HomeMode
            .navigationDestination(item: $selectedMode) { mode in
                GameView(mode: mode.gameMode)
                    .navigationBarBackButtonHidden(true) // 1) hide default chevron
                    .toolbar(.hidden, for: .navigationBar) // hide full nav bar to avoid gesture interference
            }
            // Debug: observe selection changes
            .onChange(of: selectedMode) { oldValue, newValue in
                print("selectedMode changed from", oldValue?.title ?? "nil", "to", newValue?.title ?? "nil")
            }
        }
        .sheet(isPresented: $isShowingShopSheet) {
            ShopSheetView(
                onDismiss: { isShowingShopSheet = false },
                onBuy: { pack in
                    // TODO: Hook into StoreKit purchase flow for the selected pack.
                    // For now, just log selection and dismiss.
                    print("Selected pack: \(pack)")
                    isShowingShopSheet = false
                }
            )
            .presentationDetents([.fraction(0.35), .medium]) // slide-up sizes
            .presentationDragIndicator(.visible)
        }
    }
}

private struct ShopSheetView: View {
    enum UndoPack: String, CaseIterable, Identifiable {
        case five = "5 Undos"
        case twenty = "20 Undos"
        case sixty = "60 Undos"
        
        var id: String { rawValue }
        
        var priceLabel: String {
            switch self {
            case .five: return "3 SAR"
            case .twenty: return "10 SAR"
            case .sixty: return "30 SAR"
            }
        }
    }
    
    let onDismiss: () -> Void
    let onBuy: (UndoPack) -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            
            
            VStack(spacing: 12) {
                ShopOptionRow(title: UndoPack.five.rawValue, price: UndoPack.five.priceLabel) {
                    onBuy(.five)
                }
                ShopOptionRow(title: UndoPack.twenty.rawValue, price: UndoPack.twenty.priceLabel) {
                    onBuy(.twenty)
                }
                ShopOptionRow(title: UndoPack.sixty.rawValue, price: UndoPack.sixty.priceLabel) {
                    onBuy(.sixty)
                }
            }
        }
        .padding(.top,24)
        .padding()
        
    }
}

private struct ShopOptionRow: View {
    let title: String
    let price: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundColor(.primary)
                    Text(price)
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(.secondarySystemBackground))
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HomeView()
}
