//
//  MovieDTO.swift
//  MovieTask
//
//  Created by NCS on 25/12/25.
//

import Foundation

struct MovieDTO: Codable, Identifiable {
    let id: String
    let title: String
    let year: String
    let type: String
    let poster: String
    
    enum CodingKeys: String, CodingKey {
        case id = "imdbID"
        case title = "Title"
        case year = "Year"
        case type = "Type"
        case poster = "Poster"
    }
}
