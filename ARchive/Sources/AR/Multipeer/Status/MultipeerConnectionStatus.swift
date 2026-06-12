import SwiftUI

enum MultipeerConnectionStatus {
    case connected
    case searching
    case unavailable

    var title: String {
        switch self {
        case .connected:
            return "연결됨"
        case .searching:
            return "탐색 중"
        case .unavailable:
            return "혼자 보기"
        }
    }

    var tintColor: Color {
        switch self {
        case .connected:
            return .green
        case .searching:
            return .yellow
        case .unavailable:
            return .gray
        }
    }
}
