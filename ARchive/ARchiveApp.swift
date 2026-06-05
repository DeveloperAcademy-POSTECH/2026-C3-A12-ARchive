//
//  ARchiveApp.swift
//  ARchive
//
//  Created by 김나영 on 5/28/26.
//

import SwiftUI
import SwiftData

@main
struct ARchiveApp: App {
    
    var modelContainer: ModelContainer {
        let schema = Schema([ARRecordModel.self,ARSpaceModel.self,UserProfileModel.self]) // 이 모델들을 스키마로 만들어 준다
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            cloudKitDatabase: .automatic) // modelConfiguration으로 모델 관리 규칙을 설정한다
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("ModelContainer 생성 실패: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            OnboardingContainerView()
        }
        .modelContainer(modelContainer) // 모델이 하나 뿐이라면 (for:Friend.self) -> Friend: 데이터 설계도, .modelContainer: 데이터를 저장하고 불러오는 관리자, ContentView: 데이터를 화면에 보여주는 역할
    }
}
