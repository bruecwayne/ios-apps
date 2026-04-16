import Foundation
import FirebaseFirestore
import FirebaseStorage

@MainActor
final class ChatService: ObservableObject {
    @Published var messages: [Message] = []
    private let db = Firestore.firestore()
    private let storage = Storage.storage()
    private var listener: ListenerRegistration?
    private let familyId: String

    init(familyId: String) {
        self.familyId = familyId
    }

    func start() {
        listener = db.collection("families").document(familyId)
            .collection("messages")
            .order(by: "createdAt", descending: false)
            .limit(toLast: 200)
            .addSnapshotListener { [weak self] snap, _ in
                guard let docs = snap?.documents else { return }
                self?.messages = docs.compactMap { try? $0.data(as: Message.self) }
            }
    }

    func stop() { listener?.remove() }

    func sendText(_ text: String, senderId: String, senderName: String) async throws {
        let m = Message(senderId: senderId, senderName: senderName,
                        kind: .text, text: text, mediaURL: nil,
                        duration: nil, createdAt: Date())
        try db.collection("families").document(familyId)
            .collection("messages").addDocument(from: m)
    }

    func sendMedia(data: Data, kind: MessageKind, duration: Double?,
                   senderId: String, senderName: String, ext: String) async throws {
        let path = "families/\(familyId)/\(UUID().uuidString).\(ext)"
        let ref = storage.reference().child(path)
        _ = try await ref.putDataAsync(data)
        let url = try await ref.downloadURL().absoluteString
        let m = Message(senderId: senderId, senderName: senderName,
                        kind: kind, text: nil, mediaURL: url,
                        duration: duration, createdAt: Date())
        try db.collection("families").document(familyId)
            .collection("messages").addDocument(from: m)
    }
}
