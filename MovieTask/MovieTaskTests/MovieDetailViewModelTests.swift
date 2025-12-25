//
//  MovieDetailViewModelTests.swift
//  MovieTaskTests
//
//  Created by NCS on 25/12/25.
//

import XCTest
@testable import MovieTask

@MainActor
final class MovieDetailViewModelTests: XCTestCase {
    var sut: MovieDetailViewModel!
    var mockMovieService: MockMovieService!
    var mockPersistenceService: MockPersistenceService!
    
    override func setUp() {
        super.setUp()
        mockMovieService = MockMovieService()
        mockPersistenceService = MockPersistenceService()
        sut = MovieDetailViewModel(
            imdbID: "tt0111161",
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
    
    func testLoadMovieDetailsSuccess() async {
        // Given
        let mockDetail = MovieDetail(
            from: MovieDetailDTO(
                title: "Test",
                year: "2024",
                rated: "PG",
                released: "01 Jan 2024",
                runtime: "120 min",
                genre: "Drama",
                director: "Director",
                writer: "Writer",
                actors: "Actors",
                plot: "Plot",
                language: "English",
                country: "USA",
                awards: "Awards",
                poster: "url",
                imdbRating: "8.5",
                imdbVotes: "1000",
                imdbID: "tt0111161",
                response: "True"
            )
        )
        mockMovieService.mockDetailResult = mockDetail
        
        // When
        sut.send(.loadDetails(imdbID: sut.imdbID))
        _ = await sut.movieDetailTask?.value
        
        // Then
        XCTAssertNotNil(sut.model.movieDetail)
        XCTAssertEqual(sut.model.movieDetail?.title, "Test")
    }
}
