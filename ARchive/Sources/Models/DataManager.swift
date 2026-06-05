//
//  DataManager.swift
//  ARchive
//
//  Created by Jeong Eunho on 6/5/26.
//
import Foundation
import ARKit
import SwiftData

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
        context.insert(record)
        save(context: context)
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
    //TODO: AR 배치 정보 저장
    //anchorID, spaceID, worldData 저장.
    
    //TODO: Library 조회
    //내가 작성한 ARRecordModel 목록 조회, content Type에 따라서 적절히 변환해서 보여주기
    func MyARRecord(authorID: String,context: ModelContext) -> [ARRecordModel]{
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
