//
//  Untitled.swift
//  ARchive
//
//  Created by DS on 6/5/26.
//

import Foundation
internal import Combine

class ARSpaceState: ObservableObject {
    static let shared = ARSpaceState()
    @Published var isSharedReady: Bool = false
    
    private init() {}
}
