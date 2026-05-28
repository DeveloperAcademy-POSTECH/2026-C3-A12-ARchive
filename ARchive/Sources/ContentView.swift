//
//  ContentView.swift
//  ARchive
//
//  Created by 김나영 on 5/28/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("hello")
                .font(.SFProText.semibold.font(size: 30))
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
