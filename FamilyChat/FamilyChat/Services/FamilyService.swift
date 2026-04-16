import Foundation
import FirebaseFirestore

@MainActor
final class FamilyService: ObservableObject {
    @Published var pendingMembers: [FamilyMember] = []
    @Published var approvedMembers: [FamilyMember] = []

    private let db = Firestore.firestore()
    private var listener: ListenerRegistration?

    func listen(familyId: String) {
        listener = db.collection("families").document(familyId)
            .collection("members")
            .addSnapshotListener { [weak self] snap, _ in
                let all = snap?.documents.compactMap { try? $0.data(as: FamilyMember.self) } ?? []
                self?.pendingMembers = all.filter { $0.status == .pending }
                self?.approvedMembers = all.filter { $0.status == .approved }
            }
    }

    func stop() { listener?.remove() }

    func approve(_ member: FamilyMember, familyId: String) async throws {
        guard let id = member.id else { return }
        try await db.collection("families").document(familyId)
            .collection("members").document(id)
            .updateData(["status": MemberStatus.approved.rawValue])
    }

    func reject(_ member: FamilyMember, familyId: String) async throws {
        guard let id = member.id else { return }
        try await db.collection("families").document(familyId)
            .collection("members").document(id)
            .updateData(["status": MemberStatus.rejected.rawValue])
    }

    static func createFamily(name: String, adminUid: String) async throws -> String {
        let db = Firestore.firestore()
        let code = String(UUID().uuidString.prefix(6)).uppercased()
        let fam = Family(name: name, inviteCode: code,
                         adminUids: [adminUid], createdAt: Date())
        let ref = db.collection("families").document()
        try ref.setData(from: fam)
        return ref.documentID
    }
}
