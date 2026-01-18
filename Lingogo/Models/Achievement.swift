//
//  Achievement.swift
//  Lingogo
//

import Foundation

struct Achievement: Codable, Identifiable {
    let id: String
    let name: String
    let description: String
    let iconName: String
    let category: String
    let tier: Int
    let requirementType: String
    let requirementValue: Int
    let xpReward: Int
    let gemReward: Int
    let isUnlocked: Bool?
    let unlockedAt: Date?
    let progress: Int?

    var progressPercentage: Double {
        guard let progress = progress else { return isUnlocked == true ? 1.0 : 0.0 }
        return min(Double(progress) / Double(requirementValue), 1.0)
    }

    var tierStars: String {
        String(repeating: "⭐", count: tier)
    }
}

struct LeaderboardEntry: Codable, Identifiable {
    let id: String
    let rank: Int
    let userId: String
    let userName: String
    let avatarUrl: String?
    let weeklyXp: Int
    let league: String
    let isPromoted: Bool
    let isRelegated: Bool
    let isCurrentUser: Bool?

    var rankDisplay: String {
        switch rank {
        case 1: return "🥇"
        case 2: return "🥈"
        case 3: return "🥉"
        default: return "\(rank)"
        }
    }
}

struct LeagueInfo: Codable {
    let currentLeague: String
    let nextLeague: String?
    let xpToNextLeague: Int?
    let weeklyXp: Int
    let rank: Int?
    let totalParticipants: Int
    let promotionZone: Int
    let relegationZone: Int
}

struct ShopItem: Codable, Identifiable {
    let id: String
    let name: String
    let description: String
    let iconName: String
    let category: String
    let price: Int
    let currency: String
    let effect: String
    let duration: Int?
    let isAvailable: Bool
}

struct UserInventory: Codable, Identifiable {
    let id: String
    let itemId: String
    let quantity: Int
    let item: ShopItem?
}
