import SwiftUI

struct LoginView: View {
    let authService: AuthService
    @State private var email = ""
    @State private var password = ""
    @State private var showRegister = false
    @State private var showError = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    // Logo
                    VStack(spacing: Theme.Spacing.sm) {
                        Image(systemName: "leaf.fill")
                            .font(.system(size: 56))
                            .foregroundStyle(Theme.Colors.primary)
                        Text("NutriCoach")
                            .font(Theme.Fonts.largeTitle)
                        Text("Your AI Nutrition Partner")
                            .font(Theme.Fonts.body)
                            .foregroundStyle(Theme.Colors.textSecondary)
                    }
                    .padding(.top, 60)

                    // Form
                    VStack(spacing: Theme.Spacing.md) {
                        TextField("Email", text: $email)
                            .textFieldStyle(.roundedBorder)
                            .textContentType(.emailAddress)
                            .autocapitalization(.none)
                            .keyboardType(.emailAddress)

                        SecureField("Password", text: $password)
                            .textFieldStyle(.roundedBorder)
                            .textContentType(.password)

                        if let error = authService.errorMessage {
                            Text(error)
                                .font(Theme.Fonts.caption)
                                .foregroundStyle(Theme.Colors.destructive)
                                .multilineTextAlignment(.center)
                        }

                        Button {
                            Task {
                                try? await authService.login(email: email, password: password)
                            }
                        } label: {
                            if authService.isLoading {
                                ProgressView()
                                    .tint(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                            } else {
                                Text("Sign In")
                                    .font(Theme.Fonts.headline)
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                            }
                        }
                        .background(Theme.Colors.primary)
                        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
                        .disabled(email.isEmpty || password.isEmpty || authService.isLoading)
                        .opacity(email.isEmpty || password.isEmpty ? 0.6 : 1)
                    }
                    .padding(.horizontal, Theme.Spacing.lg)

                    Button("Don't have an account? Sign Up") {
                        showRegister = true
                    }
                    .font(Theme.Fonts.body)
                    .foregroundStyle(Theme.Colors.primary)
                }
            }
            .sheet(isPresented: $showRegister) {
                RegisterView(authService: authService)
            }
        }
    }
}
