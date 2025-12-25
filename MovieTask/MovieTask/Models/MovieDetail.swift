//
//  MovieDetail.swift
//  MovieTask
//
//  Created by NCS on 25/12/25.
//

import Foundation

struct MovieDetail: Identifiable {
    let id: String
    let title: String
    let year: String
    let rated: String
    let released: String
    let runtime: String
    let genre: String
    let director: String
    let writer: String
    let actors: String
    let plot: String
    let language: String
    let country: String
    let awards: String
    let poster: String
    let imdbRating: String
    let imdbVotes: String
    let imdbID: String
    
    init(from dto: MovieDetailDTO) {
        self.id = dto.imdbID
        self.title = dto.title
        self.year = dto.year
        self.rated = dto.rated
        self.released = dto.released
        self.runtime = dto.runtime
        self.genre = dto.genre
        self.director = dto.director
        self.writer = dto.writer
        self.actors = dto.actors
        self.plot = dto.plot
        self.language = dto.language
        self.country = dto.country
        self.awards = dto.awards
        self.poster = dto.poster
        self.imdbRating = dto.imdbRating
        self.imdbVotes = dto.imdbVotes
        self.imdbID = dto.imdbID
    }
}
