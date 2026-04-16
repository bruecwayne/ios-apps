import SwiftUI

struct AdminView: View {
    @EnvironmentObject var auth: AuthService
    @StateObject private var family = FamilyService()

    private var familyId: String {
        UserDefaults.standard.string(forKey: "familyId") ?? ""
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Pending requests") {
                    if family.pendingMembers.isEmpty {
                        Text("None").foregroundStyle(.secondary)
                    }
                    ForEach(family.pendingMembers) { m in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(m.displayName).font(.headline)
                                Text(m.email).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button("Approve") {
                                Task { try? await family.approve(m, familyId: familyId) }
                            }.buttonStyle(.borderedProminent)
                            Button("Reject") {
                                Task { try? await family.reject(m, familyId: familyId) }
                            }.buttonStyle(.bordered).tint(.red)
                        }
                    }
                }

                Section("Members") {
                    ForEach(family.approvedMembers) { m in
                        HStack {
                            Text(m.displayName)
                            Spacer()
                            Text(m.role.rawValue).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Admin")
            .onAppear { family.listen(familyId: familyId) }
            .onDisappear { family.stop() }
        }
    }
}
