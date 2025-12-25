//
//  NetworkServiceTest.swift
//  MovieTaskTests
//
//  Created by NCS on 25/12/25.
//

import XCTest
@testable import MovieTask

@MainActor
final class NetworkServiceTest: XCTestCase {
    var sut: NetworkService!
    var mockSession: URLSession!
    
    override func setUp() {
        super.setUp()
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]
        mockSession = URLSession(configuration: config)
        sut = NetworkServiceImp(session: mockSession)
    }
    
    override func tearDown() {
        super.tearDown()
        sut = nil
        mockSession = nil
        MockURLProtocol.mockResponse = nil
        MockURLProtocol.mockError = nil
    }
    
    func testFetchSuccess() async throws {
        // Given
        let expectedMovie = MovieDTO(
            id: "tt0111161",
            title: "Shawshank",
            year: "1994",
            type: "movie",
            poster: "url"
        )
        
        let searchResponse = SearchResponse(
            search: [expectedMovie],
            totalResults: "1",
            response: "True",
            error: nil
        )
        
        let jsonData = try JSONEncoder().encode(searchResponse)
        MockURLProtocol.mockResponse = (data: jsonData, response: HTTPURLResponse(
            url: URL(string: "https://test.com")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )!)
        
        // When
        let endpoint = APIEndpoint.searchMovies(query: "test")
        let result: SearchResponse = try await sut.fetch(endpoint)
        
        // Then
        XCTAssertEqual(result.response, "True")
        XCTAssertEqual(result.search?.count, 1)
        XCTAssertEqual(result.search?.first?.title, "Shawshank")
    }
    
    func testFetch404Error() async throws {
        // Given
        let response = HTTPURLResponse(
            url: URL(string: "https://test.com")!,
            statusCode: 404,
            httpVersion: nil,
            headerFields: nil
        )!
        MockURLProtocol.mockResponse = (data: Data(), response: response)
        
        // When & Then
        let endpoint = APIEndpoint.searchMovies(query: "test")
        do {
            let _: SearchResponse = try await sut.fetch(endpoint)
            XCTFail("Should have thrown")
        } catch NetworkError.notFound {
            XCTAssertTrue(true)
        } catch {
            XCTFail("Wrong error type: \(error)")
        }
    }
    
    func testFetch500Error() async throws {
        // Given
        let response = HTTPURLResponse(
            url: URL(string: "https://test.com")!,
            statusCode: 500,
            httpVersion: nil,
            headerFields: nil
        )!
        MockURLProtocol.mockResponse = (data: Data(), response: response)
        
        // When & Then
        let endpoint = APIEndpoint.searchMovies(query: "test")
        do {
            let _: SearchResponse = try await sut.fetch(endpoint)
            XCTFail("Should have thrown")
        } catch NetworkError.serverError(let code) {
            XCTAssertEqual(code, 500)
        } catch {
            XCTFail("Wrong error type")
        }
    }
    
    func testFetchDecodingError() async throws {
        // Given
        let response = HTTPURLResponse(
            url: URL(string: "https://test.com")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )!
        MockURLProtocol.mockResponse = (data: "invalid json".data(using: .utf8)!, response: response)
        
        // When & Then
        let endpoint = APIEndpoint.searchMovies(query: "test")
        do {
            let _: SearchResponse = try await sut.fetch(endpoint)
            XCTFail("Should have thrown")
        } catch NetworkError.decodingError {
            XCTAssertTrue(true)
        } catch {
            XCTFail("Wrong error type: \(error)")
        }
    }
}
