import SwiftUI

struct HomeView: View {
    @EnvironmentObject var auth: AuthService

    var body: some View {
        TabView {
            ChatView()
                .tabItem { Label("Chat", systemImage: "bubble.left.and.bubble.right") }

            if auth.member?.role == .admin {
                AdminView()
                    .tabItem { Label("Admin", systemImage: "person.3") }
            }

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gear") }
        }
    }
}

struct SettingsView: View {
    @EnvironmentObject var auth: AuthService
    var body: some View {
        NavigationStack {
            Form {
                if let m = auth.member {
                    LabeledContent("Name", value: m.displayName)
                    LabeledContent("Email", value: m.email)
                    LabeledContent("Role", value: m.role.rawValue)
                }
                Button("Sign out", role: .destructive) { auth.signOut() }
            }.navigationTitle("Settings")
        }
    }
}
