//
//  MovieListModel.swift
//  MovieTask
//
//  Created by NCS on 25/12/25.
//

import Foundation

struct MovieListModel {
    var movies: [Movie] = []
    var searchQuery: String = ""
    var currentPage: Int = 1
    var isLoading: Bool = false
    var error: NetworkError? = nil
    var selectedMovie: Movie? = nil
    var favorites: Set<String> = []
    var hasMoreResults: Bool = true
}
