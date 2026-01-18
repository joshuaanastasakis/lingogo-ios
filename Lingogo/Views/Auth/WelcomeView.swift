//
//  WelcomeView.swift
//  Lingogo
//

import SwiftUI

struct WelcomeView: View {
    @State private var showSignIn = false
    @State private var showSignUp = false

    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [Color.green.opacity(0.1), Color.white],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 40) {
                    Spacer()

                    // Logo and Title
                    VStack(spacing: 16) {
                        Image(systemName: "globe")
                            .font(.system(size: 80))
                            .foregroundColor(.green)

                        Text("Lingogo")
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundColor(.primary)

                        Text("Learn languages the fun way")
                            .font(.title3)
                            .foregroundColor(.secondary)
                    }

                    // Language flags
                    HStack(spacing: 20) {
                        ForEach(["🇬🇷", "🇪🇸", "🇩🇪"], id: \.self) { flag in
                            Text(flag)
                                .font(.system(size: 40))
                        }
                    }

                    Spacer()

                    // Action buttons
                    VStack(spacing: 16) {
                        Button {
                            showSignUp = true
                        } label: {
                            Text("Get Started")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.green)
                                .cornerRadius(12)
                        }

                        Button {
                            showSignIn = true
                        } label: {
                            Text("I Already Have an Account")
                                .font(.headline)
                                .foregroundColor(.green)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.green.opacity(0.1))
                                .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                }
            }
            .navigationDestination(isPresented: $showSignIn) {
                SignInView()
            }
            .navigationDestination(isPresented: $showSignUp) {
                SignUpView()
            }
        }
    }
}

#Preview {
    WelcomeView()
}
