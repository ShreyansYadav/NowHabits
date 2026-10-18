//  SignInView.swift
//  NowHabits

import SwiftUI
import AuthenticationServices

struct SignInView: View {
    @AppStorage("isOnboardingCompleted") private var isOnboardingCompleted = false
    @State private var authManager = AuthManager.shared
    @State private var isSigningIn = false
    @State private var errorMessage: String?

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "sparkles.rectangle.stack.fill")
                .font(.system(size: 64))
                .foregroundStyle(.indigo)

            Text("Welcome to NowHabits")
                .font(.title.bold())

            Text("Sign in to save your habits and streaks to your account.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Spacer()

            SignInWithAppleButton(.signIn, onRequest: { _ in }, onCompletion: { _ in })
                .signInWithAppleButtonStyle(.black)
                .frame(height: 50)
                .padding(.horizontal, 32)
                .allowsHitTesting(false)
                .overlay(
                    Button(action: signIn) {
                        Color.clear
                            .contentShape(Rectangle())
                    }
                    .disabled(isSigningIn)
                )

            Button("I'll sign in later") {
                authManager.continueAsGuest()
            }
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.secondary)
            .padding(.top, 4)

            if isSigningIn {
                ProgressView()
            }

            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .padding(.horizontal, 32)
            }

            Spacer()
        }
    }

    private func signIn() {
        guard !isSigningIn else { return }
        isSigningIn = true
        errorMessage = nil
        Task {
            do {
                try await authManager.signInWithApple()
            } catch {
                if (error as NSError).code != ASAuthorizationError.canceled.rawValue {
                    errorMessage = "Sign in failed. Please try again."
                }
            }
            isSigningIn = false
        }
    }
}

#Preview {
    SignInView()
}
