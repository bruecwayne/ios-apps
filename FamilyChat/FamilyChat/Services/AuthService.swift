import Foundation
import FirebaseAuth
import FirebaseFirestore

@MainActor
final class AuthService: ObservableObject {
    @Published var user: User?
    @Published var member: FamilyMember?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let db = Firestore.firestore()
    private var handle: AuthStateDidChangeListenerHandle?

    init() {
        handle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            Task { @MainActor in
                self?.user = user
                if let uid = user?.uid {
                    await self?.loadMember(uid: uid)
                } else {
                    self?.member = nil
                }
            }
        }
    }

    func signUp(email: String, password: String, displayName: String, familyId: String) async {
        isLoading = true; defer { isLoading = false }
        do {
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            let change = result.user.createProfileChangeRequest()
            change.displayName = displayName
            try await change.commitChanges()

            let m = FamilyMember(
                uid: result.user.uid,
                displayName: displayName,
                email: email,
                photoURL: nil,
                status: .pending,
                role: .member,
                joinedAt: Date()
            )
            try db.collection("families").document(familyId)
                .collection("members").document(result.user.uid)
                .setData(from: m)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func signIn(email: String, password: String) async {
        isLoading = true; defer { isLoading = false }
        do {
            try await Auth.auth().signIn(withEmail: email, password: password)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func signOut() {
        try? Auth.auth().signOut()
    }

    private func loadMember(uid: String) async {
        // TODO: resolve current familyId from user profile claim or lookup.
        // Simplest MVP: store familyId in UserDefaults after first join/login.
        guard let familyId = UserDefaults.standard.string(forKey: "familyId") else { return }
        do {
            let snap = try await db.collection("families").document(familyId)
                .collection("members").document(uid).getDocument()
            self.member = try snap.data(as: FamilyMember.self)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
