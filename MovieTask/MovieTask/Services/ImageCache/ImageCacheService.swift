//
//  ImageCacheService.swift
//  MovieTask
//
//  Created by NCS on 25/12/25.
//

import Foundation

protocol ImageCacheService {
    func loadImage(from urlString: String) async throws -> Data
}

class ImageCacheServiceImp: ImageCacheService {
    private let cache = NSCache<NSString, NSData>()
    private let session: URLSession
    private let fileManager = FileManager.default
    private var cacheDirectory: URL {
        let paths = fileManager.urls(for: .cachesDirectory, in: .userDomainMask)
        return paths[0].appendingPathComponent("com.movie.imagecache")
    }
    
    init(session: URLSession = .shared) {
        self.session = session
        setupCacheDirectory()
    }
    
    private func setupCacheDirectory() {
        try? fileManager.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
    }
    
    func loadImage(from urlString: String) async throws -> Data {
        let key = (urlString as NSString)
        
        if let cachedData = cache.object(forKey: key) {
            return cachedData as Data
        }
        
        guard let url = URL(string: urlString) else {
            throw NetworkError.invalidURL
        }
        
        let (data, _) = try await session.data(from: url)
        cache.setObject(data as NSData, forKey: key)
        
        return data
    }
}
