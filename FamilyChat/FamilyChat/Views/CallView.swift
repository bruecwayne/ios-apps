import SwiftUI
import AgoraRtcKit

struct CallView: View {
    @ObservedObject var call: CallService
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 24) {
            Text(call.inCall ? "In call" : "Connecting…").font(.title2)
            Text("Remote participants: \(call.remoteUids.count)")
                .foregroundStyle(.secondary)
            Spacer()
            Button(role: .destructive) {
                call.leave()
                dismiss()
            } label: {
                Label("End call", systemImage: "phone.down.fill")
                    .padding()
            }.buttonStyle(.borderedProminent)
        }.padding()
    }
}
