//
//  CreateMode.swift
//  ARchive
//
//  Created by 김나영 on 6/3/26.
//


enum CreateMode: String, Identifiable {
    case postIt
    case polaroid
    
    var id: String { self.rawValue }
}