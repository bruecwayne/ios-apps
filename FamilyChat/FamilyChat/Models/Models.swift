import Foundation
import FirebaseFirestore

enum MemberStatus: String, Codable {
    case pending, approved, rejected
}

enum MemberRole: String, Codable {
    case admin, member
}

struct FamilyMember: Identifiable, Codable {
    @DocumentID var id: String?
    var uid: String
    var displayName: String
    var email: String
    var photoURL: String?
    var status: MemberStatus
    var role: MemberRole
    var joinedAt: Date
}

enum MessageKind: String, Codable {
    case text, photo, voice, callLog
}

struct Message: Identifiable, Codable {
    @DocumentID var id: String?
    var senderId: String
    var senderName: String
    var kind: MessageKind
    var text: String?
    var mediaURL: String?
    var duration: Double?
    var createdAt: Date
}

struct Family: Identifiable, Codable {
    @DocumentID var id: String?
    var name: String
    var inviteCode: String
    var adminUids: [String]
    var createdAt: Date
}
