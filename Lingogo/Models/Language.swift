//
//  Language.swift
//  Lingogo
//

import Foundation

struct Language: Codable, Identifiable, Hashable {
    let code: String
    let name: String
    let nativeName: String
    let flag: String
    let script: String
    let direction: String
    let hasRomanization: Bool
    let hasGender: Bool
    let genderCount: Int?
    let hasCases: Bool
    let hasAlphabet: Bool
    let isActive: Bool

    var id: String { code }

    var flagEmoji: String {
        switch flag.lowercased() {
        case "gr": return "🇬🇷"
        case "es": return "🇪🇸"
        case "de": return "🇩🇪"
        case "fr": return "🇫🇷"
        case "it": return "🇮🇹"
        case "pt": return "🇵🇹"
        case "jp": return "🇯🇵"
        default: return "🌐"
        }
    }

    static let greek = Language(
        code: "el",
        name: "Greek",
        nativeName: "Ελληνικά",
        flag: "gr",
        script: "Greek",
        direction: "ltr",
        hasRomanization: true,
        hasGender: true,
        genderCount: 3,
        hasCases: true,
        hasAlphabet: true,
        isActive: true
    )

    static let spanish = Language(
        code: "es",
        name: "Spanish",
        nativeName: "Español",
        flag: "es",
        script: "Latin",
        direction: "ltr",
        hasRomanization: false,
        hasGender: true,
        genderCount: 2,
        hasCases: false,
        hasAlphabet: false,
        isActive: true
    )

    static let german = Language(
        code: "de",
        name: "German",
        nativeName: "Deutsch",
        flag: "de",
        script: "Latin",
        direction: "ltr",
        hasRomanization: false,
        hasGender: true,
        genderCount: 3,
        hasCases: true,
        hasAlphabet: false,
        isActive: true
    )
}
