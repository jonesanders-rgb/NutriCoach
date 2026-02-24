import SwiftUI

struct RegisterView: View {
    let authService: AuthService
    @Environment(\.dismiss) private var dismiss
    @State private var displayName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""

    private var passwordsMatch: Bool { password == confirmPassword }
    private var isValid: Bool {
        !email.isEmpty && password.count >= 8 && passwordsMatch && !displayName.isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    VStack(spacing: Theme.Spacing.sm) {
                        Image(systemName: "person.badge.plus")
                            .font(.system(size: 48))
                            .foregroundStyle(Theme.Colors.primary)
                        Text("Create Account")
                            .font(Theme.Fonts.title)
                    }
                    .padding(.top, Theme.Spacing.xl)

                    VStack(spacing: Theme.Spacing.md) {
                        TextField("Display Name", text: $displayName)
                            .textFieldStyle(.roundedBorder)
                            .textContentType(.name)

                        TextField("Email", text: $email)
                            .textFieldStyle(.roundedBorder)
                            .textContentType(.emailAddress)
                            .autocapitalization(.none)
                            .keyboardType(.emailAddress)

                        SecureField("Password (min 8 characters)", text: $password)
                            .textFieldStyle(.roundedBorder)
                            .textContentType(.newPassword)

                        SecureField("Confirm Password", text: $confirmPassword)
                            .textFieldStyle(.roundedBorder)
                            .textContentType(.newPassword)

                        if !confirmPassword.isEmpty && !passwordsMatch {
                            Text("Passwords don't match")
                                .font(Theme.Fonts.caption)
                                .foregroundStyle(Theme.Colors.destructive)
                        }

                        if let error = authService.errorMessage {
                            Text(error)
                                .font(Theme.Fonts.caption)
                                .foregroundStyle(Theme.Colors.destructive)
                        }

                        Button {
                            Task {
                                try? await authService.register(
                                    email: email,
                                    password: password,
                                    displayName: displayName
                                )
                                dismiss()
                            }
                        } label: {
                            if authService.isLoading {
                                ProgressView().tint(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                            } else {
                                Text("Create Account")
                                    .font(Theme.Fonts.headline)
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                            }
                        }
                        .background(isValid ? Theme.Colors.primary : Theme.Colors.primary.opacity(0.4))
                        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
                        .disabled(!isValid || authService.isLoading)
                    }
                    .padding(.horizontal, Theme.Spacing.lg)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
