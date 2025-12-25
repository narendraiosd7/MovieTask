//
//  MovieService.swift
//  MovieTask
//
//  Created by NCS on 25/12/25.
//

import Foundation

protocol MovieService {
    func searchMovies(query: String, page: Int) async throws -> [Movie]
    func getMovieDetails(imdbID: String) async throws -> MovieDetail
}

class MovieServiceImp: MovieService {
    private let service: NetworkService
    
    init(service: NetworkService = NetworkServiceImp()) {
        self.service = service
    }
    
    func searchMovies(query: String, page: Int) async throws -> [Movie] {
        let endpoint = APIEndpoint.searchMovies(query: query, page: page)
        let response: SearchResponse = try await service.fetch(endpoint)
        
        guard response.response == "True", let searchResults = response.search else {
            throw NetworkError.invalidResponse
        }
        
        return searchResults.map { Movie(from: $0) }
    }
    
    func getMovieDetails(imdbID: String) async throws -> MovieDetail {
        let endpoint = APIEndpoint.getMovieDetails(imdbID: imdbID)
        let response: MovieDetailDTO = try await service.fetch(endpoint)
        
        guard response.response == "True" else {
            throw NetworkError.invalidResponse
        }
        
        return MovieDetail(from: response)
    }
}
