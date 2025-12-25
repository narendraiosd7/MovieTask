//
//  SearchResponse.swift
//  MovieTask
//
//  Created by NCS on 25/12/25.
//

import Foundation

struct SearchResponse: Codable {
    let search: [MovieDTO]?
    let totalResults: String?
    let response: String?
    let error: String?
    
    enum CodingKeys: String, CodingKey {
        case search = "Search"
        case totalResults
        case response = "Response"
        case error = "Error"
    }
}
