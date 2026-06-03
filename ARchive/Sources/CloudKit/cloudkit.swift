//
//  cloudkit.swift
//  ARchive
//
//  Created by Jeong Eunho on 6/2/26.
//
import SwiftUI
import CloudKit

func saveToCloud(){
    let container = CKContainer.default()
    let publicDatabase = container.publicCloudDatabase
    
    let record = CKRecord(recordType: "Test")
    record["testMessage"] = "클라우드킷 연동 테스트"
    publicDatabase.save(record) { (record, error) in
        if let error = error {
            print("저장실패: \(error.localizedDescription)")
        } else {
            print("저장성공! -> 웹 콘솔 확인하기")
        }
    }
}
