//
//  Constants.swift
//  MovieTask
//
//  Created by NCS on 25/12/25.
//

import Foundation

enum Constants {
    enum API {
        static let baseURL = "https://www.omdbapi.com"
        static let apiKey = "37a75407"
        static let timeout = 30.0
    }
    
    enum Cache {
        static let maxImageCacheSize = 100 * 1024 * 1024 // 100 MB
        static let imageExpireTime = 24 * 60 * 60 // 24 hours
    }
    
    enum Validation {
        static let minSearchLength = 1
        static let maxSearchLength = 100
    }
}
