//
//  MovieListIntent.swift
//  MovieTask
//
//  Created by NCS on 25/12/25.
//

import Foundation

enum MovieListIntent {
    case searchMovies(query: String)
    case loadNextPage
    case toggleFavorite(movie: Movie)
    case showDetail(movie: Movie)
    case clearResults
    case retry
    case loadFavorites
}

