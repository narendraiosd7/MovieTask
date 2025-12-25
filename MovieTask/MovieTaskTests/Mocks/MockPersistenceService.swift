//
//  MockPersistenceService.swift
//  MovieTaskTests
//
//  Created by NCS on 25/12/25.
//

import Foundation
@testable import MovieTask

class MockPersistenceService: PersistenceService {
    var savedMovies: [Movie] = []
    var isFavoriteMock = false
    
    func saveFavorite(movie: Movie) async throws {
        savedMovies.append(movie)
    }
    
    func removeFavorite(imdbID: String) async throws {
        savedMovies.removeAll { $0.imdbID == imdbID }
    }
    
    func isFavorite(imdbID: String) async throws -> Bool {
        return savedMovies.contains { $0.imdbID == imdbID }
    }
    
    func getAllFavorites() async throws -> [Movie] {
        return savedMovies
    }
}
