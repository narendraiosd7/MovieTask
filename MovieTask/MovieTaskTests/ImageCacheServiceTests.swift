//
//  ImageCacheServiceTests.swift
//  MovieTaskTests
//
//  Created by NCS on 25/12/25.
//

import XCTest
@testable import MovieTask

@MainActor
final class ImageCacheServiceTests: XCTestCase {
    var sut: ImageCacheService!
    var mockSession: URLSession!
    
    override func setUp() {
        super.setUp()
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockImageURLProtocol.self]
        mockSession = URLSession(configuration: config)
        sut = ImageCacheServiceImp(session: mockSession)
    }
    
    override func tearDown() {
        super.tearDown()
        sut = nil
        mockSession = nil
        MockImageURLProtocol.mockData = nil
        MockImageURLProtocol.mockError = nil
    }
    
    func testLoadImageSuccess() async throws {
        // Given
        let testData = "test image data".data(using: .utf8)!
        MockImageURLProtocol.mockData = testData
        
        // When
        let result = try await sut.loadImage(from: "https://example.com/image.jpg")
        
        // Then
        XCTAssertEqual(result, testData)
    }
    
    func testLoadImageFromCache() async throws {
        // Given
        let testData = "test image data".data(using: .utf8)!
        MockImageURLProtocol.mockData = testData
        let url = "https://example.com/image.jpg"
        
        // When - Load twice
        _ = try await sut.loadImage(from: url)
        let cachedResult = try await sut.loadImage(from: url)
        
        // Then
        XCTAssertEqual(cachedResult, testData)
    }
}
