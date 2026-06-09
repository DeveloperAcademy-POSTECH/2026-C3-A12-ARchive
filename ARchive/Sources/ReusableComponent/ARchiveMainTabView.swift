//
//  ARchiveMainTabView.swift
//  ARchive
//
//  Created by Jeong Eunho on 6/8/26.
//

import SwiftUI

enum ARchiveMainTab {
    case ar
    case library
}

// TODO: - TabView를 활용한 AR/Library 메인 탭 전환
struct ARchiveMainTabView: View {
    @State private var selectedTab: ARchiveMainTab = .ar
    
    var body: some View {
        TabView(selection: $selectedTab) {
            ARSceneView()
                .tabItem {
                    Label("AR", systemImage: "plus.viewfinder")
                }
                .tag(ARchiveMainTab.ar)
            
            LibraryView()
                .tabItem {
                    Label("라이브러리", systemImage: "archivebox")
                }
                .tag(ARchiveMainTab.library)
        }
        .tabViewStyle(.automatic)
    }
}

#Preview {
    ARchiveMainTabView()
}
