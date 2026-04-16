import Foundation
import AgoraRtcKit

final class CallService: NSObject, ObservableObject {
    @Published var inCall = false
    @Published var remoteUids: [UInt] = []

    private var engine: AgoraRtcEngineKit?
    private let appId: String = "YOUR_AGORA_APP_ID"

    func setup() {
        let cfg = AgoraRtcEngineConfig()
        cfg.appId = appId
        engine = AgoraRtcEngineKit.sharedEngine(with: cfg, delegate: self)
    }

    func joinVideoCall(channel: String, token: String?, uid: UInt = 0) {
        engine?.enableVideo()
        engine?.setClientRole(.broadcaster)
        engine?.joinChannel(byToken: token, channelId: channel,
                            info: nil, uid: uid) { [weak self] _, _, _ in
            DispatchQueue.main.async { self?.inCall = true }
        }
    }

    func joinAudioCall(channel: String, token: String?, uid: UInt = 0) {
        engine?.disableVideo()
        engine?.enableAudio()
        engine?.joinChannel(byToken: token, channelId: channel,
                            info: nil, uid: uid) { [weak self] _, _, _ in
            DispatchQueue.main.async { self?.inCall = true }
        }
    }

    func leave() {
        engine?.leaveChannel(nil)
        inCall = false
        remoteUids = []
    }
}

extension CallService: AgoraRtcEngineDelegate {
    func rtcEngine(_ engine: AgoraRtcEngineKit, didJoinedOfUid uid: UInt, elapsed: Int) {
        DispatchQueue.main.async { self.remoteUids.append(uid) }
    }
    func rtcEngine(_ engine: AgoraRtcEngineKit, didOfflineOfUid uid: UInt, reason: AgoraUserOfflineReason) {
        DispatchQueue.main.async { self.remoteUids.removeAll { $0 == uid } }
    }
}
