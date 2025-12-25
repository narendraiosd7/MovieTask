//
//  PersistenceServiceTests.swift
//  MovieTaskTests
//
//  Created by NCS on 25/12/25.
//

import XCTest
import SwiftData
@testable import MovieTask

@MainActor
final class PersistenceServiceTests: XCTestCase {
    var sut: PersistenceService!
    var modelContext: ModelContext!
    
    override func setUp() {
        super.setUp()
        let schema = Schema([MovieModel.self])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: true
        )
        let modelContainer = try! ModelContainer(
            for: schema,
            configurations: [modelConfiguration]
        )
        modelContext = ModelContext(modelContainer)
        sut = PersistenceServiceImp(modelContext: modelContext)
    }
    
    override func tearDown() {
        super.tearDown()
        sut = nil
        modelContext = nil
    }
    
    func testSaveFavorite() async throws {
        // Given
        let movie = Movie(
            id: "tt0111161",
            title: "Test",
            year: "2024",
            imdbID: "tt0111161",
            type: "movie",
            poster: "url"
        )
        
        // When
        try await sut.saveFavorite(movie: movie)
        
        // Then
        let isFavorite = try await sut.isFavorite(imdbID: "tt0111161")
        XCTAssertTrue(isFavorite)
    }
    
    func testRemoveFavorite() async throws {
        // Given
        let movie = Movie(
            id: "tt0111161",
            title: "Test",
            year: "2024",
            imdbID: "tt0111161",
            type: "movie",
            poster: "url"
        )
        try await sut.saveFavorite(movie: movie)
        
        // When
        try await sut.removeFavorite(imdbID: "tt0111161")
        
        // Then
        let isFavorite = try await sut.isFavorite(imdbID: "tt0111161")
        XCTAssertFalse(isFavorite)
    }
    
    func testGetAllFavorites() async throws {
        // Given
        let movie1 = Movie(
            id: "tt1",
            title: "Test1",
            year: "2024",
            imdbID: "tt1",
            type: "movie",
            poster: "url1"
        )
        let movie2 = Movie(
            id: "tt2",
            title: "Test2",
            year: "2024",
            imdbID: "tt2",
            type: "movie",
            poster: "url2"
        )
        
        // When
        try await sut.saveFavorite(movie: movie1)
        try await sut.saveFavorite(movie: movie2)
        let favorites = try await sut.getAllFavorites()
        
        // Then
        XCTAssertEqual(favorites.count, 2)
        XCTAssertTrue(favorites.map { $0.imdbID }.contains("tt1"))
        XCTAssertTrue(favorites.map { $0.imdbID }.contains("tt2"))
    }
    
    func testIsFavoriteReturnsFalseForNonExistent() async throws {
        // Given & When
        let isFavorite = try await sut.isFavorite(imdbID: "nonexistent")
        
        // Then
        XCTAssertFalse(isFavorite)
    }
}
