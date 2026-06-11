import SwiftUI

enum MultipeerConnectionState: String, Codable {
    case connected
    case searching
    case solo

    var title: String {
        switch self {
        case .connected: return "연결됨"
        case .searching: return "탐색 중"
        case .solo: return "혼자 보기"
        }
    }

    var color: Color {
        switch self {
        case .connected: return .green
        case .searching: return .yellow
        case .solo: return .gray
        }
    }
}
