//
//  DataManager.swift
//  ARchive
//
//  Created by Jeong Eunho on 6/5/26.
//
import Foundation
import ARKit
import SwiftData
import simd

@MainActor
class DataManager {
    static let shared = DataManager()
    private init(){}
    
    func save(context: ModelContext){
        do {
            try context.save()
        } catch {
            print("저장 실패")
        }
    }
    
    //TODO: 내가 작성한 기록 저장 (postIt, polaroid)
    func saveARRecord(_ record: ARRecordModel, context: ModelContext){
        // SwiftData 저장 흐름 확인용 로그
        print("[SwiftData] ARRecord 저장 시작 anchorID: \(record.anchorID), spaceID: \(record.spaceID), authorID: \(record.authorID)")
        context.insert(record)
        save(context: context)
        print("[SwiftData] ARRecord 저장 완료 recordID: \(record.id)")
    }
    
    // TODO: - SwiftData 저장을 위한 ARSpaceModel 저장
    func saveARSpace(_ space: ARSpaceModel, context: ModelContext){
        // SwiftData 공간 저장 확인용 로그
        print("[SwiftData] ARSpace 저장 시작 spaceID: \(space.id), name: \(space.spaceName)")
        context.insert(space)
        save(context: context)
        print("[SwiftData] ARSpace 저장 완료 spaceID: \(space.id)")
    }
    
    // TODO: - 테스트용 ARWorldMap 초기화
    func clearWorldMap(for space: ARSpaceModel, context: ModelContext) {
        // 저장된 ARWorldMap만 초기화하고 기존 ARRecordModel 기록은 유지
        space.worldData = nil
        save(context: context)
        print("[ARWorldMap] 초기화 완료 spaceID: \(space.id)")
    }
    
    //TODO: 작성한 기록 조회
    func fetchARRecord(context: ModelContext) -> [ARRecordModel]{
        let descriptor = FetchDescriptor<ARRecordModel>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        do {
            return try context.fetch(descriptor)
        } catch {
            print("조회 실패")
            return []
        }
    }
    
    // MARK: - 앱 재실행 복원을 위한 기본 ARSpaceModel 조회
    func fetchDefaultARSpace(context: ModelContext) -> ARSpaceModel? {
        let defaultSpaceName = "기본 공간"
        let descriptor = FetchDescriptor<ARSpaceModel>(
            predicate: #Predicate { space in
                space.spaceName == defaultSpaceName
            }
        )
        do {
            let space = try context.fetch(descriptor).first
            // 기본 공간 조회 확인용 로그
            print("[SwiftData] 기본 공간 조회 결과: \(space?.id.uuidString ?? "nil")")
            return space
        } catch {
            print("기본 공간 조회 실패")
            return nil
        }
    }
    
    // MARK: - 같은 AR 공간에 저장된 기록 조회
    func fetchARRecords(spaceID: UUID, context: ModelContext) -> [ARRecordModel]{
        let descriptor = FetchDescriptor<ARRecordModel>(
            predicate: #Predicate { record in
                record.spaceID == spaceID
            },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        do {
            let records = try context.fetch(descriptor)
            // 공간별 기록 조회 확인용 로그
            print("[SwiftData] 공간 기록 조회 완료 spaceID: \(spaceID), count: \(records.count)")
            return records
        } catch {
            print("공간 기록 조회 실패")
            return []
        }
    }
    
    // MARK: - ARWorldMap 저장을 위한 현재 ARSession 맵 저장
    func saveCurrentWorldMap(from session: ARSession, to space: ARSpaceModel, context: ModelContext) {
        session.getCurrentWorldMap { worldMap, error in
            if let error {
                print("ARWorldMap 생성 실패: \(error.localizedDescription)")
                return
            }
            
            guard let worldMap else {
                print("ARWorldMap 생성 실패")
                return
            }
            
            do {
                let data = try NSKeyedArchiver.archivedData(withRootObject: worldMap, requiringSecureCoding: true)
                
                Task { @MainActor in
                    // 현재 공간의 worldData에 ARWorldMap을 저장해서 앱 재실행 후 같은 공간을 복원
                    space.worldData = data
                    // ARWorldMap 저장 확인용 로그
                    print("[ARWorldMap] 저장 준비 완료 spaceID: \(space.id), dataSize: \(data.count) bytes")
                    self.save(context: context)
                    print("[ARWorldMap] 저장 완료 spaceID: \(space.id)")
                }
            } catch {
                print("ARWorldMap 인코딩 실패")
            }
        }
    }
    
    // TODO: - 저장된 Data를 ARWorldMap으로 복원
    func decodeWorldMap(from data: Data) -> ARWorldMap? {
        do {
            return try NSKeyedUnarchiver.unarchivedObject(ofClass: ARWorldMap.self, from: data)
        } catch {
            print("ARWorldMap 디코딩 실패")
            return nil
        }
    }
    
    // TODO: - PostIt 재실행 복원 fallback을 위한 transform 인코딩
    func encodeTransform(_ transform: simd_float4x4) -> Data {
        var matrix = transform
        return Data(bytes: &matrix, count: MemoryLayout<simd_float4x4>.size)
    }
    
    // TODO: - 저장된 transform Data를 simd_float4x4로 복원
    func decodeTransform(from data: Data) -> simd_float4x4? {
        guard data.count == MemoryLayout<simd_float4x4>.size else { return nil }
        
        var matrix = matrix_identity_float4x4
        _ = withUnsafeMutableBytes(of: &matrix) { matrixBuffer in
            data.copyBytes(to: matrixBuffer)
        }
        return matrix
    }
    
    //TODO: UIImage -> Data로 변환
    func UIimageToData(image: UIImage) -> Data? {
        let image = UIImage(named: "imagefile")
        let data = image?.jpegData(compressionQuality: 0.8)
        print("JPEG로 변환 성공: \(data)")
        return data
    }
    
    //TODO: Library 조회
    //내가 작성한 ARRecordModel 목록 조회, content Type에 따라서 적절히 변환해서 보여주기
    func fetchMyARRecord(authorID: String,context: ModelContext) -> [ARRecordModel]{
        let descriptor = FetchDescriptor<ARRecordModel>(
            predicate: #Predicate {record in
                record.authorID == authorID},
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        do {
            return try context.fetch(descriptor)
        } catch {
            print("내 기록조회 실패")
            return []
        }
    }
}
