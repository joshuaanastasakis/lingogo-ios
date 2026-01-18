//
//  ShopView.swift
//  Lingogo
//

import SwiftUI

struct ShopView: View {
    @EnvironmentObject var userStatsManager: UserStatsManager
    @State private var shopItems: [ShopItem] = []
    @State private var isLoading = true
    @State private var selectedCategory = 0
    @State private var showPurchaseConfirmation = false
    @State private var selectedItem: ShopItem?

    let categories = ["Power-ups", "Hearts", "Cosmetics"]

    var body: some View {
        VStack(spacing: 0) {
            // Gems balance
            gemsBalance

            // Category selector
            categorySelector

            // Items grid
            if isLoading {
                Spacer()
                ProgressView()
                Spacer()
            } else {
                itemsGrid
            }
        }
        .navigationTitle("Shop")
        .task {
            await loadShopItems()
        }
        .alert("Purchase Item", isPresented: $showPurchaseConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Buy") {
                if let item = selectedItem {
                    Task {
                        await purchaseItem(item)
                    }
                }
            }
        } message: {
            if let item = selectedItem {
                Text("Buy \(item.name) for \(item.price) gems?")
            }
        }
    }

    private var gemsBalance: some View {
        HStack {
            Image(systemName: "diamond.fill")
                .font(.title)
                .foregroundColor(.cyan)

            VStack(alignment: .leading) {
                Text("\(userStatsManager.stats?.gems ?? 0)")
                    .font(.title2.bold())
                Text("Gems")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Button {
                // In-app purchase for gems
            } label: {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("Get More")
                }
                .font(.subheadline.bold())
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.cyan)
                .cornerRadius(20)
            }
        }
        .padding()
        .background(Color(.systemGray6))
    }

    private var categorySelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(categories.indices, id: \.self) { index in
                    Button {
                        withAnimation {
                            selectedCategory = index
                        }
                    } label: {
                        Text(categories[index])
                            .font(.subheadline.bold())
                            .foregroundColor(selectedCategory == index ? .white : .primary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(selectedCategory == index ? Color.green : Color(.systemGray5))
                            .cornerRadius(20)
                    }
                }
            }
            .padding()
        }
    }

    private var itemsGrid: some View {
        let filteredItems = shopItems.filter { item in
            switch selectedCategory {
            case 0: return item.category == "power-up"
            case 1: return item.category == "hearts"
            case 2: return item.category == "cosmetic"
            default: return true
            }
        }

        return ScrollView {
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                ForEach(filteredItems) { item in
                    ShopItemCard(item: item) {
                        selectedItem = item
                        showPurchaseConfirmation = true
                    }
                }
            }
            .padding()
        }
    }

    private func loadShopItems() async {
        isLoading = true

        do {
            shopItems = try await userStatsManager.fetchShopItems()
        } catch {
            print("Error loading shop items: \(error)")
            // Use placeholder items
            shopItems = [
                ShopItem(id: "1", name: "Streak Freeze", description: "Protect your streak for one day", price: 200, category: "power-up", iconName: "snowflake"),
                ShopItem(id: "2", name: "Double XP", description: "Earn double XP for 15 minutes", price: 150, category: "power-up", iconName: "star.fill"),
                ShopItem(id: "3", name: "Heart Refill", description: "Refill all hearts", price: 350, category: "hearts", iconName: "heart.fill"),
                ShopItem(id: "4", name: "Infinite Hearts", description: "Unlimited hearts for 1 hour", price: 500, category: "hearts", iconName: "heart.circle.fill"),
                ShopItem(id: "5", name: "Gold Profile", description: "Gold border for your profile", price: 1000, category: "cosmetic", iconName: "person.crop.circle.badge.checkmark"),
                ShopItem(id: "6", name: "Custom Icon", description: "Unlock custom app icons", price: 800, category: "cosmetic", iconName: "app.fill")
            ]
        }

        isLoading = false
    }

    private func purchaseItem(_ item: ShopItem) async {
        do {
            try await userStatsManager.purchaseItem(itemId: item.id)
            await userStatsManager.fetchStats()
        } catch {
            print("Error purchasing item: \(error)")
        }
    }
}

struct ShopItemCard: View {
    let item: ShopItem
    let onPurchase: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            // Icon
            ZStack {
                Circle()
                    .fill(iconBackground)
                    .frame(width: 60, height: 60)

                Image(systemName: item.iconName ?? "gift.fill")
                    .font(.title)
                    .foregroundColor(iconColor)
            }

            // Name
            Text(item.name)
                .font(.headline)
                .multilineTextAlignment(.center)

            // Description
            Text(item.description)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)

            // Price
            Button {
                onPurchase()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "diamond.fill")
                        .font(.caption)
                    Text("\(item.price)")
                        .font(.headline)
                }
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .background(Color.cyan)
                .cornerRadius(16)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }

    private var iconBackground: Color {
        switch item.category {
        case "power-up": return .orange.opacity(0.2)
        case "hearts": return .red.opacity(0.2)
        case "cosmetic": return .purple.opacity(0.2)
        default: return .gray.opacity(0.2)
        }
    }

    private var iconColor: Color {
        switch item.category {
        case "power-up": return .orange
        case "hearts": return .red
        case "cosmetic": return .purple
        default: return .gray
        }
    }
}

#Preview {
    NavigationStack {
        ShopView()
            .environmentObject(UserStatsManager.shared)
    }
}
