import SwiftUI

struct MultipeerStatusBadge: View {
    let status: MultipeerConnectionStatus
    let peerCount: Int

    private var title: String {
        switch status {
        case .connected:
            return peerCount > 1 ? "\(peerCount)명 연결됨" : status.title
        case .searching, .unavailable:
            return status.title
        }
    }

    var body: some View {
        HStack(spacing: 8) {
            ZStack(alignment: .topTrailing) {
                Image(systemName: "person.line.dotted.person")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.primary)

                Circle()
                    .fill(status.tintColor)
                    .frame(width: 8, height: 8)
                    .overlay {
                        Circle()
                            .stroke(.white.opacity(0.9), lineWidth: 1)
                    }
                    .offset(x: 4, y: -4)
            }
            .frame(width: 24, height: 24)

            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
        }
        .padding(.horizontal, 12)
        .frame(height: 36)
        .glassEffect(.regular, in: Capsule())
        .accessibilityLabel("멀티피어 연결 상태 \(title)")
    }
}
