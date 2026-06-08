//
//  PolaroidModel.swift
//  ARchive
//
//  Created by JENNA on 6/2/26.
//

import Foundation
import UIKit

struct PolaroidModel {
    var text: String
    var authorName: String
    var dateString: String
    var image: UIImage?
    
    init(text: String, authorName: String, dateString: String? = nil, image: UIImage? = nil) {
        self.text = text
        self.authorName = authorName
        self.image = image
        
        if let providedDate = dateString {
            self.dateString = providedDate
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "yy.MM.dd(E)"
            formatter.locale = Locale(identifier: "ko_KR")
            
            self.dateString = formatter.string(from: Date())
        }
    }
}
