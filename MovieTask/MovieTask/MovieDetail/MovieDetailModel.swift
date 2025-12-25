//
//  MovieDetailModel.swift
//  MovieTask
//
//  Created by NCS on 25/12/25.
//

import Foundation

struct MovieDetailModel {
    var movieDetail: MovieDetail? = nil
    var isLoading: Bool = false
    var error: NetworkError? = nil
    var isFavorite: Bool = false
}
