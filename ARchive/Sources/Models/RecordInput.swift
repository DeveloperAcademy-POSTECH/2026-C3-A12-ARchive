//
//  RecordInput.swift
//  ARchive
//
//  Created by Jeong Eunho on 6/1/26.
//
//MARK: RecordInput 파일 설명
/*
 ARRecord가 입력해야 하는 값들이 많아 템플릿처럼 만들어놓으면 좋을 것 같아 만들어봤습니다.
 폴라로이드/포스트잇 생성시 받아야 하는 필수만 넣었고,
 cloudkit용 CKRecord로 변환시에 넣어도 된다고 판단한 값들은 뺐습니다. 수정 환영,,,,
 */


//아래는 활용 예시입니다!!
/*
import SwiftUI

struct ARPolaroidCreationView: View {
    @State private var polaroidText = ""

    let imageData: Data
    let locationData: Data
    let onComplete: (CreatePolaroidInput) -> Void

    var body: some View {
        VStack {
            TextField("짧은 문구를 입력하세요", text: $polaroidText)

            Button("기록 완료") {
                let input = CreatePolaroidInput(
                    newText: polaroidText,
                    imageData: imageData,
                    locationData: locationData
                )
                onComplete(input)
            }
        }
    }
}
 */


import Foundation

struct CreatePostItInput{
    let text: String
    let colorHex: String
    let locationData: Data // 위치 정보 값을 넘겨주는 변수
}

struct CreatePolaroidInput{
    let newText: String
    let imageData: Data
    let locationData: Data // 위치 정보 값을 넘겨주는 변수
}

struct UpdateTextInput{
    let recordID: UUID
    let newText: String
}
