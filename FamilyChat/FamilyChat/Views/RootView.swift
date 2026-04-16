import SwiftUI

struct RootView: View {
    @EnvironmentObject var auth: AuthService

    var body: some View {
        Group {
            if auth.user == nil {
                AuthView()
            } else if let member = auth.member {
                switch member.status {
                case .pending:  PendingApprovalView()
                case .rejected: RejectedView()
                case .approved: HomeView()
                }
            } else {
                ProgressView("Loading…")
            }
        }
    }
}

struct PendingApprovalView: View {
    @EnvironmentObject var auth: AuthService
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "hourglass").font(.system(size: 64))
            Text("Waiting for family admin approval").font(.headline)
            Text("You'll get in once an admin approves your request.")
                .multilineTextAlignment(.center).foregroundStyle(.secondary)
            Button("Sign out") { auth.signOut() }
        }.padding()
    }
}

struct RejectedView: View {
    @EnvironmentObject var auth: AuthService
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "xmark.octagon").font(.system(size: 64)).foregroundStyle(.red)
            Text("Access denied").font(.headline)
            Button("Sign out") { auth.signOut() }
        }.padding()
    }
}
