import SwiftUI

struct SettingsView: View {
    let dependencies: DependencyContainer
    @State private var showLogoutConfirm = false

    var body: some View {
        List {
            Section("Profile") {
                NavigationLink {
                    ProfileEditView(apiClient: dependencies.apiClient)
                } label: {
                    Label("Edit Profile", systemImage: "person.fill")
                }
                NavigationLink {
                    GoalsEditView(apiClient: dependencies.apiClient)
                } label: {
                    Label("Goals & Targets", systemImage: "target")
                }
            }

            Section("Preferences") {
                NavigationLink {
                    Text("Notification settings coming soon")
                        .foregroundStyle(Theme.Colors.textSecondary)
                } label: {
                    Label("Notifications", systemImage: "bell.fill")
                }
                NavigationLink {
                    Text("Unit preferences coming soon")
                        .foregroundStyle(Theme.Colors.textSecondary)
                } label: {
                    Label("Units", systemImage: "ruler")
                }
            }

            Section("Data") {
                HStack {
                    Label("Sync Status", systemImage: "arrow.triangle.2.circlepath")
                    Spacer()
                    if dependencies.appState.isConnected {
                        Text("Connected")
                            .font(Theme.Fonts.caption)
                            .foregroundStyle(Theme.Colors.success)
                    } else {
                        Text("Offline")
                            .font(Theme.Fonts.caption)
                            .foregroundStyle(Theme.Colors.warning)
                    }
                }
                NavigationLink {
                    Text("Export functionality coming soon")
                        .foregroundStyle(Theme.Colors.textSecondary)
                } label: {
                    Label("Export Data", systemImage: "square.and.arrow.up")
                }
            }

            Section("About") {
                HStack {
                    Text("Version")
                    Spacer()
                    Text("1.0.0")
                        .foregroundStyle(Theme.Colors.textSecondary)
                }
                NavigationLink {
                    Text("Privacy policy coming soon")
                } label: {
                    Text("Privacy Policy")
                }
            }

            Section {
                Button(role: .destructive) {
                    showLogoutConfirm = true
                } label: {
                    Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
                        .foregroundStyle(Theme.Colors.destructive)
                }
            }
        }
        .navigationTitle("Settings")
        .alert("Sign Out?", isPresented: $showLogoutConfirm) {
            Button("Cancel", role: .cancel) {}
            Button("Sign Out", role: .destructive) {
                Task { await dependencies.authService.logout() }
            }
        } message: {
            Text("You'll need to sign in again to access your data.")
        }
    }
}

struct ProfileEditView: View {
    let apiClient: APIClient
    @State private var profile: ProfileDTO?
    @State private var displayName = ""
    @State private var isSaving = false

    var body: some View {
        Form {
            if let profile {
                Section("Personal Info") {
                    TextField("Display Name", text: $displayName)
                    if let age = profile.age { LabeledContent("Age", value: "\(age)") }
                    if let gender = profile.gender { LabeledContent("Gender", value: gender.capitalized) }
                    if let h = profile.heightCm { LabeledContent("Height", value: "\(Int(h)) cm") }
                    if let w = profile.weightKg { LabeledContent("Weight", value: String(format: "%.1f kg", w)) }
                }

                Section("Targets") {
                    if let cal = profile.calorieTarget { LabeledContent("Calories", value: "\(cal) kcal") }
                    if let p = profile.proteinTargetG { LabeledContent("Protein", value: "\(p)g") }
                    if let c = profile.carbTargetG { LabeledContent("Carbs", value: "\(c)g") }
                    if let f = profile.fatTargetG { LabeledContent("Fat", value: "\(f)g") }
                }
            } else {
                ProgressView("Loading profile...")
            }
        }
        .navigationTitle("Profile")
        .task {
            profile = try? await apiClient.get("/profile")
            displayName = profile?.displayName ?? ""
        }
    }
}

struct GoalsEditView: View {
    let apiClient: APIClient

    var body: some View {
        Form {
            Section {
                Text("Goal editing will be available in a future update")
                    .foregroundStyle(Theme.Colors.textSecondary)
            }
        }
        .navigationTitle("Goals & Targets")
    }
}
