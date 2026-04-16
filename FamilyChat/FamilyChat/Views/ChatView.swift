import SwiftUI
import PhotosUI

struct ChatView: View {
    @EnvironmentObject var auth: AuthService
    @StateObject private var chat: ChatService
    @StateObject private var call = CallService()
    @State private var text = ""
    @State private var photoItem: PhotosPickerItem?
    @State private var showCallSheet = false

    init() {
        let fid = UserDefaults.standard.string(forKey: "familyId") ?? ""
        _chat = StateObject(wrappedValue: ChatService(familyId: fid))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 8) {
                            ForEach(chat.messages) { m in
                                MessageRow(message: m, isMe: m.senderId == auth.user?.uid)
                                    .id(m.id)
                            }
                        }.padding()
                    }
                    .onChange(of: chat.messages.count) { _, _ in
                        if let last = chat.messages.last?.id {
                            withAnimation { proxy.scrollTo(last, anchor: .bottom) }
                        }
                    }
                }

                HStack {
                    PhotosPicker(selection: $photoItem, matching: .images) {
                        Image(systemName: "photo")
                    }
                    TextField("Message", text: $text)
                        .textFieldStyle(.roundedBorder)
                    Button {
                        Task { await send() }
                    } label: { Image(systemName: "paperplane.fill") }
                        .disabled(text.trimmingCharacters(in: .whitespaces).isEmpty)
                }.padding()
            }
            .navigationTitle("Family")
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button { startCall(video: false) } label: { Image(systemName: "phone.fill") }
                    Button { startCall(video: true) }  label: { Image(systemName: "video.fill") }
                }
            }
            .sheet(isPresented: $showCallSheet) {
                CallView(call: call)
            }
            .onAppear {
                chat.start()
                call.setup()
            }
            .onDisappear { chat.stop() }
            .onChange(of: photoItem) { _, newItem in
                Task { await sendPhoto(newItem) }
            }
        }
    }

    private func send() async {
        guard let uid = auth.user?.uid, let name = auth.member?.displayName else { return }
        let body = text
        text = ""
        try? await chat.sendText(body, senderId: uid, senderName: name)
    }

    private func sendPhoto(_ item: PhotosPickerItem?) async {
        guard let item,
              let data = try? await item.loadTransferable(type: Data.self),
              let uid = auth.user?.uid,
              let name = auth.member?.displayName else { return }
        try? await chat.sendMedia(data: data, kind: .photo, duration: nil,
                                  senderId: uid, senderName: name, ext: "jpg")
        photoItem = nil
    }

    private func startCall(video: Bool) {
        let channel = UserDefaults.standard.string(forKey: "familyId") ?? "family"
        if video {
            call.joinVideoCall(channel: channel, token: nil)
        } else {
            call.joinAudioCall(channel: channel, token: nil)
        }
        showCallSheet = true
    }
}

struct MessageRow: View {
    let message: Message
    let isMe: Bool

    var body: some View {
        HStack {
            if isMe { Spacer() }
            VStack(alignment: isMe ? .trailing : .leading, spacing: 2) {
                Text(message.senderName).font(.caption).foregroundStyle(.secondary)
                bubble
            }
            if !isMe { Spacer() }
        }
    }

    @ViewBuilder
    private var bubble: some View {
        switch message.kind {
        case .text:
            Text(message.text ?? "")
                .padding(10)
                .background(isMe ? Color.blue.opacity(0.8) : Color.gray.opacity(0.2))
                .foregroundStyle(isMe ? .white : .primary)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        case .photo:
            if let urlStr = message.mediaURL, let url = URL(string: urlStr) {
                AsyncImage(url: url) { $0.resizable().scaledToFit() } placeholder: { ProgressView() }
                    .frame(maxWidth: 220).clipShape(RoundedRectangle(cornerRadius: 12))
            }
        case .voice:
            Label("Voice \(Int(message.duration ?? 0))s", systemImage: "waveform")
                .padding(10)
                .background(Color.gray.opacity(0.2))
                .clipShape(Capsule())
        case .callLog:
            Text(message.text ?? "Call").font(.caption).foregroundStyle(.secondary)
        }
    }
}
