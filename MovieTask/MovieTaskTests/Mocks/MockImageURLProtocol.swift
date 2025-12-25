//
//  MockImageURLProtocol.swift
//  MovieTaskTests
//
//  Created by NCS on 25/12/25.
//

import Foundation

final class MockImageURLProtocol: URLProtocol {
    static var mockData: Data?
    static var mockError: Error?
    
    override class func canInit(with request: URLRequest) -> Bool {
        return true
    }
    
    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        return request
    }
    
    override func startLoading() {
        if let error = MockImageURLProtocol.mockError {
            client?.urlProtocol(self, didFailWithError: error)
        } else if let data = MockImageURLProtocol.mockData {
            let response = URLResponse(
                url: request.url!,
                mimeType: "image/jpeg",
                expectedContentLength: data.count,
                textEncodingName: nil
            )
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        }
    }
    
    override func stopLoading() {}
}
