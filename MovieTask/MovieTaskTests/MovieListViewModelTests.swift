//
//  MovieListViewModelTests.swift
//  MovieTaskTests
//
//  Created by NCS on 25/12/25.
//

import XCTest
@testable import MovieTask

@MainActor
final class MovieListViewModelTests: XCTestCase {
    var sut: MovieListViewModel!
    var mockMovieService: MockMovieService!
    var mockPersistenceService: MockPersistenceService!
    
    override func setUp() {
        super.setUp()
        mockMovieService = MockMovieService()
        mockPersistenceService = MockPersistenceService()
        sut = MovieListViewModel(
            movieService: mockMovieService,
            persistenceService: mockPersistenceService
        )
    }
    
    override func tearDown() {
        super.tearDown()
        sut = nil
        mockMovieService = nil
        mockPersistenceService = nil
    }
    
    func testSearchMoviesSuccess() async {
        // Given
        let mockMovie = Movie(
            id: "tt0111161",
            title: "Test",
            year: "2024",
            imdbID: "tt0111161",
            type: "movie",
            poster: "url"
        )
        mockMovieService.mockSearchResult = [mockMovie]
        
        // When
        sut.send(.searchMovies(query: "test"))
        try? await Task.sleep(nanoseconds: 100_000_000)
        
        // Then
        XCTAssertEqual(sut.model.movies.count, 1)
        XCTAssertEqual(sut.model.movies.first?.title, "Test")
        XCTAssertNil(sut.model.error)
    }
    
    func testSearchMoviesWithInvalidQuery() async {
        // When
        sut.send(.searchMovies(query: ""))
        _ = await sut.movieTask?.value
        
        // Then
        XCTAssertNotNil(sut.model.error)
    }
    
    func testToggleFavorite() async {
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
        sut.send(.toggleFavorite(movie: movie))
        _ = await sut.movieTask?.value
        
        // Then
        XCTAssertTrue(sut.model.favorites.contains("tt0111161"))
    }
    
    func testShowDetail() async {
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
        sut.send(.showDetail(movie: movie))
        _ = await sut.movieTask?.value
        
        // Then
        XCTAssertEqual(sut.model.selectedMovie?.id, movie.id)
        XCTAssertTrue(sut.showDetailView)
    }
    
    func testClearResults() async {
        // Given
        sut.model.movies = [Movie(id: "tt1", title: "Test", year: "2024", imdbID: "tt1", type: "movie", poster: "url")]
        sut.model.searchQuery = "test"
        
        // When
        sut.send(.clearResults)
        _ = await sut.movieTask?.value
        
        // Then
        XCTAssertEqual(sut.model.movies.count, 0)
        XCTAssertEqual(sut.model.searchQuery, "")
    }
}
