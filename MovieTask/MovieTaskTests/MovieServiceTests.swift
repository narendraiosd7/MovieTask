//
//  MovieServiceTests.swift
//  MovieTaskTests
//
//  Created by NCS on 25/12/25.
//

import XCTest
@testable import MovieTask

@MainActor
final class MovieServiceTests: XCTestCase {
    var sut: MovieService!
    var mockNetworkService: NetworkService!
    
    override func setUp() {
        super.setUp()
        mockNetworkService = MockNetworkService()
        sut = MovieServiceImp(service: mockNetworkService)
    }
    
    override func tearDown() {
        super.tearDown()
        sut = nil
        mockNetworkService = nil
    }
    
    func testSearchMoviesSuccess() async throws {
        // Given
        let mockDTO = MovieDTO(
            id: "tt0111161",
            title: "Test",
            year: "2024",
            type: "movie",
            poster: "url"
        )
        
        let response = SearchResponse(
            search: [mockDTO],
            totalResults: "1",
            response: "True",
            error: nil
        )
        guard let mock = mockNetworkService as? MockNetworkService else {
            XCTFail("mockNetworkService should be MockNetworkService")
            return
        }
        mock.mockResponse = response
        
        // When
        let result = try await sut.searchMovies(query: "test", page: 1)
        
        // Then
        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result.first?.title, "Test")
    }
    
    func testSearchMoviesFailed() async throws {
        // Given
        guard let mock = mockNetworkService as? MockNetworkService else {
            XCTFail("mockNetworkService should be MockNetworkService")
            return
        }
        mock.mockError = NetworkError.networkError("Network failed")
        
        // When & Then
        do {
            _ = try await sut.searchMovies(query: "test", page: 1)
            XCTFail("Should have thrown")
        } catch NetworkError.networkError {
            XCTAssertTrue(true)
        } catch {
            XCTFail("Wrong error type")
        }
    }
    
    func testGetMovieDetailsSuccess() async throws {
        // Given
        let detailDTO = MovieDetailDTO(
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
        
        guard let mock = mockNetworkService as? MockNetworkService else {
            XCTFail("mockNetworkService should be MockNetworkService")
            return
        }
        
        mock.mockDetailResponse = detailDTO
        
        // When
        let result = try await sut.getMovieDetails(imdbID: "tt0111161")
        
        // Then
        XCTAssertEqual(result.title, "Test")
        XCTAssertEqual(result.imdbRating, "8.5")
    }
}
