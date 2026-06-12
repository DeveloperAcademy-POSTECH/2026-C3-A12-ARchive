//
//  DataManager.swift
//  ARchive
//
//  Created by Jeong Eunho on 6/5/26.
//
import Foundation
import ARKit
@preconcurrency import SwiftData
import simd

@MainActor
class DataManager {
    static let shared = DataManager()
    private init(){}
    
    // TODO: - 앱 재실행 후 마지막으로 사용한 ARSpaceModel을 찾기 위한 UserDefaults key
    private let lastActiveSpaceIDKey = "lastActiveSpaceID"
    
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
    
    // TODO: - Library EditView에서 선택한 ARRecordModel을 SwiftData에서 삭제
    func deleteARRecord(_ record: ARRecordModel, context: ModelContext){
        // SwiftData 삭제 흐름 확인용 로그
        print("[SwiftData] ARRecord 삭제 시작 recordID: \(record.id), anchorID: \(record.anchorID)")
        context.delete(record)
        save(context: context)
        print("[SwiftData] ARRecord 삭제 완료")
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
    
    // TODO: - 앱 재실행 복원을 위한 기본 ARSpaceModel 조회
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
    
    // TODO: - 앱 재실행 복원을 위한 ARSpaceModel UUID 조회
    func fetchARSpace(id: UUID, context: ModelContext) -> ARSpaceModel? {
        let descriptor = FetchDescriptor<ARSpaceModel>(
            predicate: #Predicate { space in
                space.id == id
            }
        )
        do {
            let space = try context.fetch(descriptor).first
            // UUID 공간 조회 확인용 로그
            print("[SwiftData] UUID 공간 조회 결과: \(space?.id.uuidString ?? "nil")")
            return space
        } catch {
            print("UUID 공간 조회 실패")
            return nil
        }
    }
    
    // TODO: - 마지막으로 사용한 ARSpaceModel id 저장
    func saveLastActiveSpaceID(_ spaceID: UUID) {
        UserDefaults.standard.set(spaceID.uuidString, forKey: lastActiveSpaceIDKey)
        print("[ARSpace] 마지막 사용 공간 저장 spaceID: \(spaceID)")
    }
    
    // TODO: - 앱 재실행 후 마지막으로 사용한 ARSpaceModel id 조회
    func fetchLastActiveSpaceID() -> UUID? {
        guard let idString = UserDefaults.standard.string(forKey: lastActiveSpaceIDKey),
              let spaceID = UUID(uuidString: idString) else {
            print("[ARSpace] 마지막 사용 공간 조회 결과: nil")
            return nil
        }
        
        print("[ARSpace] 마지막 사용 공간 조회 결과 spaceID: \(spaceID)")
        return spaceID
    }
    
    // TODO: - 같은 AR 공간에 저장된 기록 조회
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
    
    // TODO: - ARWorldMap 저장을 위한 현재 ARSession 맵 저장
    func saveCurrentWorldMap(from session: ARSession, to space: ARSpaceModel, context: ModelContext, completion: ((Bool) -> Void)? = nil) {
        // ARWorldMap 저장 시점의 매핑 상태 확인용 로그
        let mappingStatus = session.currentFrame?.worldMappingStatus
        let anchorCount = session.currentFrame?.anchors.count ?? 0
        let spaceID = space.id
        print("[ARWorldMap] 저장 시도 spaceID: \(space.id), mappingStatus: \(worldMappingStatusText(mappingStatus)), anchorCount: \(anchorCount)")
        
        guard canSaveWorldMap(mappingStatus) else {
            print("[ARWorldMap] 저장 대기: 공간 특징점이 부족해서 더 스캔 필요")
            completion?(false)
            return
        }
        
        session.getCurrentWorldMap { worldMap, error in
            if let error {
                print("ARWorldMap 생성 실패: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    // TODO: - DataManager는 재시도하지 않고 저장 실패 결과만 ViewModel에 전달
                    completion?(false)
                }
                return
            }
            
            guard let worldMap else {
                print("ARWorldMap 생성 실패")
                DispatchQueue.main.async {
                    // TODO: 저장 실패 결과만 ViewModel에 전달
                    completion?(false)
                }
                return
            }
            
            do {
                let data = try NSKeyedArchiver.archivedData(withRootObject: worldMap, requiringSecureCoding: true)
                
                Task { @MainActor in
                    // TODO: - SwiftData ModelContext 저장은 MainActor에서 처리
                    guard let savedSpace = self.fetchARSpace(id: spaceID, context: context) else {
                        print("[ARWorldMap] 저장 실패: 대상 ARSpaceModel 조회 실패 spaceID: \(spaceID)")
                        completion?(false)
                        return
                    }
                    
                    // 현재 공간의 worldData에 ARWorldMap을 저장해서 앱 재실행 후 같은 공간을 복원
                    savedSpace.worldData = data
                    // ARWorldMap 저장 확인용 로그
                    print("[ARWorldMap] 저장 준비 완료 spaceID: \(savedSpace.id), dataSize: \(data.count) bytes")
                    self.save(context: context)
                    print("[ARWorldMap] 저장 완료 spaceID: \(savedSpace.id)")
                    completion?(true)
                }
            } catch {
                print("ARWorldMap 인코딩 실패")
                DispatchQueue.main.async {
                    // TODO:  저장 실패 결과만 ViewModel에 전달
                    completion?(false)
                }
            }
        }
    }
    
    // TODO: - ARWorldMap 저장 가능 상태인지 확인
    private func canSaveWorldMap(_ status: ARFrame.WorldMappingStatus?) -> Bool {
        switch status {
        case .extending, .mapped:
            return true
        case .notAvailable, .limited, .none:
            return false
        @unknown default:
            return false
        }
    }
    
    // TODO: - ARWorldMap 저장 상태를 사람이 읽을 수 있는 로그로 변환 (로그용)
    private func worldMappingStatusText(_ status: ARFrame.WorldMappingStatus?) -> String {
        switch status {
        case .notAvailable:
            return "notAvailable"
        case .limited:
            return "limited"
        case .extending:
            return "extending"
        case .mapped:
            return "mapped"
        case .none:
            return "nil"
        @unknown default:
            return "unknown"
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
    // (현재는 anchor 기반 복원을 우선하고 fallback 복원을 비활성화해서 사용하지 않음)
    func encodeTransform(_ transform: simd_float4x4) -> Data {
        var matrix = transform
        return Data(bytes: &matrix, count: MemoryLayout<simd_float4x4>.size)
    }
    
    // TODO: - 저장된 transform Data를 simd_float4x4로 복원
    // (현재는 anchor 기반 복원을 우선하고 fallback 복원을 비활성화해서 사용하지 않음)
    func decodeTransform(from data: Data) -> simd_float4x4? {
        guard data.count == MemoryLayout<simd_float4x4>.size else { return nil }
        
        var matrix = matrix_identity_float4x4
        _ = withUnsafeMutableBytes(of: &matrix) { matrixBuffer in
            data.copyBytes(to: matrixBuffer)
        }
        return matrix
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
