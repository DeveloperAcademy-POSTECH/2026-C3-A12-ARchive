//
//  NetworkModels.swift
//  ARchive
//
//  Created by DS on 6/5/26.
//

import Foundation
import simd

// 1. 택배 상자 라벨 (무슨 데이터인지 구분)
enum NetworkMessage: Codable {
    case postIt(SharedPostIt)
    case polaroid(SharedPolaroid)
}

// 2. 포스트잇 내용물
struct SharedPostIt: Codable {
    let id: UUID
    let text: String
    let authorName: String
    let colorName: String
    let transform: [Float] // 16개의 float 값
}

// 3. 폴라로이드 내용물 (예시)
struct SharedPolaroid: Codable {
    let id: UUID
    let authorName: String
    let transform: [Float]
}

// 💡 앵커의 '이름표'에 구겨 넣을 초소형 데이터 모델
struct CompactPostIt: Codable {
    let t: String // text
    let a: String // author
    let c: String // colorName
}

struct CompactPolaroid: Codable {
    let i: String // 이미지 식별용 문자열
    let a: String // 작성자 이름
}
// 💡 4x4 행렬 <-> [Float] 배열 변환 도우미
extension simd_float4x4 {
    var toFloatArray: [Float] {
        return [
            columns.0.x, columns.0.y, columns.0.z, columns.0.w,
            columns.1.x, columns.1.y, columns.1.z, columns.1.w,
            columns.2.x, columns.2.y, columns.2.z, columns.2.w,
            columns.3.x, columns.3.y, columns.3.z, columns.3.w
        ]
    }
    
    init(array: [Float]) {
        self.init(
            simd_float4(array[0], array[1], array[2], array[3]),
            simd_float4(array[4], array[5], array[6], array[7]),
            simd_float4(array[8], array[9], array[10], array[11]),
            simd_float4(array[12], array[13], array[14], array[15])
        )
    }
}
