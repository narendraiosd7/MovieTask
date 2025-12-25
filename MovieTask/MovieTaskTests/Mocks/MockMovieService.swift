//
//  MockMovieService.swift
//  MovieTaskTests
//
//  Created by NCS on 25/12/25.
//

import Foundation
@testable import MovieTask

final class MockMovieService: MovieService {
    var mockSearchResult: [Movie] = []
    var mockDetailResult: MovieDetail?
    var mockError: NetworkError?
    
    init(
        mockSearchResult: [Movie] = [],
        mockDetailResult: MovieDetail? = nil,
        mockError: NetworkError? = nil
    ) {
        self.mockSearchResult = mockSearchResult
        self.mockDetailResult = mockDetailResult
        self.mockError = mockError
    }
    
    func searchMovies(query: String, page: Int) async throws -> [Movie] {
        if let error = mockError {
            throw error
        }
        return mockSearchResult
    }
    
    func getMovieDetails(imdbID: String) async throws -> MovieDetail {
        if let error = mockError {
            throw error
        }
        return mockDetailResult ?? MovieDetail(from: MovieDetailDTO(
            title: "", year: "", rated: "", released: "", runtime: "", genre: "",
            director: "", writer: "", actors: "", plot: "", language: "", country: "",
            awards: "", poster: "", imdbRating: "", imdbVotes: "", imdbID: imdbID, response: "True"
        ))
    }
}
