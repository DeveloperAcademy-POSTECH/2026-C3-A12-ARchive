//
//  NetworkModels.swift
//  ARchive
//
//  Created by DS on 6/5/26.
//
// NetworkModels.swift
import Foundation

// 💡 포스트잇 이름표 압축용 초경량 모델
struct CompactPostIt: Codable {
    let t: String // text (내용)
    let a: String // author (작성자)
    let c: String // colorName (색상)
}

// 💡 폴라로이드 이름표 압축용 초경량 모델
struct CompactPolaroid: Codable {
    let i: String // imageIdentifier 또는 text (이미지 식별 데이터)
    let a: String // author (작성자)
}

// 💡 갤러리 사진 원본을 안전하게 배송하기 위한 전용 택배 상자
struct ImagePayload: Codable {
    let imageID: String
    let imageData: Data
}
