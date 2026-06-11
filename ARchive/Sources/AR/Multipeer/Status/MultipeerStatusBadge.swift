import SwiftUI

struct MultipeerStatusBadge: View {
    let state: MultipeerConnectionState
    let detailText: String

    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: "person.line.dotted.person")
                .font(.system(size: 14, weight: .semibold))

            Circle()
                .fill(state.color)
                .frame(width: 7, height: 7)
                .shadow(color: state.color.opacity(0.8), radius: state == .connected ? 5 : 0)

            Text(detailText.isEmpty ? state.title : detailText)
                .font(.system(size: 12, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 10)
        .frame(height: 32)
        .background(.black.opacity(0.45), in: Capsule())
        .overlay(
            Capsule()
                .stroke(.white.opacity(0.18), lineWidth: 1)
        )
        .accessibilityLabel("멀티피어 상태 \(state.title)")
    }
}
