//  AuthManager.swift
//  NowHabits
//
//  Native Sign in with Apple auth — no backend required for MVP.

import Foundation
import AuthenticationServices
import Observation

@Observable
final class AuthManager: NSObject {
    static let shared = AuthManager()

    private let defaults: UserDefaults
    static let userIDKey = "auth_apple_user_id"
    static let userNameKey = "user_profile_name"
    static let userEmailKey = "user_profile_email"
    static let guestModeKey = "auth_guest_mode"

    private(set) var userID: String?
    private(set) var userName: String?
    private(set) var userEmail: String?
    var isSignedIn: Bool { userID != nil || defaults.bool(forKey: Self.guestModeKey) }
    var isGuest: Bool { defaults.bool(forKey: Self.guestModeKey) }

    private var continuation: CheckedContinuation<Void, Error>?

    private init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        super.init()
        userID = defaults.string(forKey: Self.userIDKey)
        userName = defaults.string(forKey: Self.userNameKey)
        userEmail = defaults.string(forKey: Self.userEmailKey)
    }

    @MainActor
    func signInWithApple() async throws {
        try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            let request = ASAuthorizationAppleIDProvider().createRequest()
            request.requestedScopes = [.fullName, .email]
            let controller = ASAuthorizationController(authorizationRequests: [request])
            controller.delegate = self
            controller.presentationContextProvider = self
            controller.performRequests()
        }
    }

    func continueAsGuest() {
        defaults.set(true, forKey: Self.guestModeKey)
    }

    func checkExistingCredentialState() async {
        guard let userID else { return }
        let state = try? await ASAuthorizationAppleIDProvider().credentialState(forUserID: userID)
        if state == .revoked || state == .notFound {
            signOut()
        }
    }

    func signOut() {
        userID = nil
        userName = nil
        userEmail = nil
        defaults.removeObject(forKey: Self.userIDKey)
        defaults.removeObject(forKey: Self.userNameKey)
        defaults.removeObject(forKey: Self.userEmailKey)
        defaults.removeObject(forKey: Self.guestModeKey)
    }

    private func persist(id: String, name: String?, email: String?) {
        userID = id
        defaults.set(id, forKey: Self.userIDKey)

        if let name, !name.isEmpty {
            userName = name
            defaults.set(name, forKey: Self.userNameKey)
        } else if userName == nil {
            userName = "NowHabits User"
            defaults.set(userName, forKey: Self.userNameKey)
        }

        if let email, !email.isEmpty {
            userEmail = email
            defaults.set(email, forKey: Self.userEmailKey)
        }
    }
}

extension AuthManager: ASAuthorizationControllerDelegate {
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            continuation?.resume(throwing: URLError(.badServerResponse))
            continuation = nil
            return
        }

        let fullName = [credential.fullName?.givenName, credential.fullName?.familyName]
            .compactMap { $0 }
            .joined(separator: " ")

        persist(id: credential.user, name: fullName.isEmpty ? nil : fullName, email: credential.email)

        continuation?.resume()
        continuation = nil
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        continuation?.resume(throwing: error)
        continuation = nil
    }
}

extension AuthManager: ASAuthorizationControllerPresentationContextProviding {
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow } ?? ASPresentationAnchor()
    }
}
