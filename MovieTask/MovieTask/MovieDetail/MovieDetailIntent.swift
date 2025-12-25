//
//  MovieDetailIntent.swift
//  MovieTask
//
//  Created by NCS on 25/12/25.
//

import Foundation

enum MovieDetailIntent {
    case loadDetails(imdbID: String)
    case toggleFavorite(movie: Movie)
    case goBack
}
