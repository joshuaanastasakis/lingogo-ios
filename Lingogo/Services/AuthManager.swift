//
//  AuthManager.swift
//  Lingogo
//

import Foundation
import AuthenticationServices

@MainActor
class AuthManager: ObservableObject {
    static let shared = AuthManager()

    @Published var isAuthenticated = false
    @Published var isLoading = true
    @Published var currentUser: User?
    @Published var error: String?

    private let keychain = KeychainHelper.shared
    private let userDefaults = UserDefaults.standard

    private init() {
        Task {
            await checkAuthStatus()
        }
    }

    func checkAuthStatus() async {
        isLoading = true

        if let token = keychain.getToken() {
            await APIClient.shared.setAuthToken(token)
            do {
                let user: User = try await APIClient.shared.get("/user")
                self.currentUser = user
                self.isAuthenticated = true
            } catch {
                // Token might be expired
                self.signOut()
            }
        }

        isLoading = false
    }

    func signIn(email: String, password: String) async throws {
        isLoading = true
        error = nil

        defer { isLoading = false }

        struct SignInRequest: Encodable {
            let email: String
            let password: String
        }

        struct SignInResponse: Decodable {
            let token: String
            let user: User
        }

        let response: SignInResponse = try await APIClient.shared.post(
            "/auth/signin",
            body: SignInRequest(email: email, password: password)
        )

        keychain.saveToken(response.token)
        await APIClient.shared.setAuthToken(response.token)
        self.currentUser = response.user
        self.isAuthenticated = true
    }

    func signUp(email: String, password: String, firstName: String?, lastName: String?) async throws {
        isLoading = true
        error = nil

        defer { isLoading = false }

        struct SignUpRequest: Encodable {
            let email: String
            let password: String
            let firstName: String?
            let lastName: String?
        }

        struct SignUpResponse: Decodable {
            let token: String
            let user: User
        }

        let response: SignUpResponse = try await APIClient.shared.post(
            "/auth/signup",
            body: SignUpRequest(email: email, password: password, firstName: firstName, lastName: lastName)
        )

        keychain.saveToken(response.token)
        await APIClient.shared.setAuthToken(response.token)
        self.currentUser = response.user
        self.isAuthenticated = true
    }

    func signInWithApple(credential: ASAuthorizationAppleIDCredential) async throws {
        isLoading = true
        error = nil

        defer { isLoading = false }

        guard let identityToken = credential.identityToken,
              let tokenString = String(data: identityToken, encoding: .utf8) else {
            throw APIError.noData
        }

        struct AppleSignInRequest: Encodable {
            let identityToken: String
            let firstName: String?
            let lastName: String?
        }

        struct SignInResponse: Decodable {
            let token: String
            let user: User
        }

        let response: SignInResponse = try await APIClient.shared.post(
            "/auth/apple",
            body: AppleSignInRequest(
                identityToken: tokenString,
                firstName: credential.fullName?.givenName,
                lastName: credential.fullName?.familyName
            )
        )

        keychain.saveToken(response.token)
        await APIClient.shared.setAuthToken(response.token)
        self.currentUser = response.user
        self.isAuthenticated = true
    }

    func signOut() {
        keychain.deleteToken()
        Task {
            await APIClient.shared.setAuthToken(nil)
        }
        currentUser = nil
        isAuthenticated = false
    }

    func updateUser(_ updates: [String: Any]) async throws {
        struct UpdateResponse: Decodable {
            let user: User
        }

        let response: UpdateResponse = try await APIClient.shared.patch("/user", body: updates as! [String: String])
        self.currentUser = response.user
    }

    func completeOnboarding(dailyGoal: Int, targetLanguage: String) async throws {
        struct OnboardingRequest: Encodable {
            let dailyGoalMinutes: Int
            let currentLanguage: String
            let onboardingCompleted: Bool
        }

        let _: User = try await APIClient.shared.post(
            "/user/onboarding",
            body: OnboardingRequest(
                dailyGoalMinutes: dailyGoal,
                currentLanguage: targetLanguage,
                onboardingCompleted: true
            )
        )

        // Refresh user
        await checkAuthStatus()
    }
}

// MARK: - Keychain Helper

class KeychainHelper {
    static let shared = KeychainHelper()

    private let tokenKey = "com.lingogo.authToken"

    private init() {}

    func saveToken(_ token: String) {
        let data = token.data(using: .utf8)!
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: tokenKey,
            kSecValueData as String: data
        ]

        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }

    func getToken() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: tokenKey,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        if status == errSecSuccess, let data = result as? Data {
            return String(data: data, encoding: .utf8)
        }
        return nil
    }

    func deleteToken() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: tokenKey
        ]
        SecItemDelete(query as CFDictionary)
    }
}
