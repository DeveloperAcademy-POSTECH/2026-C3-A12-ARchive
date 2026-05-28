//
//  Fonts.swift
//  ARchive
//
//  Created by 김나영 on 5/28/26.
//

import Foundation
import SwiftUI

extension Font {
    enum SFProText: String {
        case black = "SF-Pro-Text-Black"
        case bold = "SF-Pro-Text-Bold"
        case heavy = "SF-Pro-Text-Heavy"
        case light = "SF-Pro-Text-Light"
        case medium = "SF-Pro-Text-Medium"
        case regular = "SF-Pro-Text-Regular"
        case semibold = "SF-Pro-Text-Semibold"
        case thin = "SF-Pro-Text-Thin"
        case ultralight = "SF-Pro-Text-Ultralight"
        
        func font(size: CGFloat) -> Font {
            return .custom(self.rawValue, size: size)
        }
    }
}
