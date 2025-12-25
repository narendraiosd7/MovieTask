//
//  Movie.swift
//  MovieTask
//
//  Created by NCS on 25/12/25.
//

import Foundation
import SwiftData

struct Movie: Identifiable, Equatable {
    let id: String
    let title: String
    let year: String
    let imdbID: String
    let type: String
    let poster: String
    
    init(id: String, title: String, year: String, imdbID: String, type: String, poster: String) {
        self.id = id
        self.title = title
        self.year = year
        self.imdbID = imdbID
        self.type = type
        self.poster = poster
    }
    
    init(from dto: MovieDTO) {
        self.id = dto.id
        self.title = dto.title
        self.year = dto.year
        self.imdbID = dto.id
        self.type = dto.type
        self.poster = dto.poster
    }
    
    init(from model: MovieModel) {
        self.id = model.id
        self.title = model.title
        self.year = model.year
        self.imdbID = model.imdbID
        self.type = model.type
        self.poster = model.poster
    }
}
