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
        case black = "SFProText-Black"
        case bold = "SFProText-Bold"
        case heavy = "SFProText-Heavy"
        case light = "SFProText-Light"
        case medium = "SFProText-Medium"
        case regular = "SFProTextRegular"
        case semibold = "SFProText-Semibold"
        case thin = "SFProText-Thin"
        case ultralight = "SFProText-Ultralight"
        
        func font(size: CGFloat) -> Font {
            return .custom(self.rawValue, size: size)
        }
    }
}
