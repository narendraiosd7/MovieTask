//
//  MovieDetailViewModel.swift
//  MovieTask
//
//  Created by NCS on 25/12/25.
//

import Foundation
import Combine

@MainActor
class MovieDetailViewModel: ObservableObject {
    @Published var model: MovieDetailModel = MovieDetailModel()
    
    private let movieService: MovieService
    private let persistenceService: PersistenceService
    let imdbID: String
    var movieDetailTask: Task<Void, Never>?
    
    init(
        imdbID: String,
        movieService: MovieService = MovieServiceImp(),
        persistenceService: PersistenceService = PersistenceServiceImp()
    ) {
        self.imdbID = imdbID
        self.movieService = movieService
        self.persistenceService = persistenceService
        
        Task {
            await loadMovieDetails()
            await checkFavorite()
        }
    }
    
    func send(_ intent: MovieDetailIntent) {
        movieDetailTask =  Task {
            switch intent {
            case .loadDetails(let imdbID):
                await loadMovieDetailsWithID(imdbID)
            case .toggleFavorite(let movie):
                await toggleFavorite(movie: movie)
            case .goBack:
                break
            }
        }
    }
    
    private func loadMovieDetails() async {
        model.isLoading = true
        model.error = nil
        
        do {
            let detail = try await movieService.getMovieDetails(imdbID: imdbID)
            model.movieDetail = detail
        } catch {
            model.error = error as? NetworkError
        }
        
        model.isLoading = false
    }
    
    private func loadMovieDetailsWithID(_ imdbID: String) async {
        model.isLoading = true
        model.error = nil
        
        do {
            let detail = try await movieService.getMovieDetails(imdbID: imdbID)
            model.movieDetail = detail
        } catch {
            model.error = error as? NetworkError
        }
        
        model.isLoading = false
    }
    
    private func toggleFavorite(movie: Movie) async {
        let isFavorite = model.isFavorite
        
        do {
            if isFavorite {
                try await persistenceService.removeFavorite(imdbID: movie.imdbID)
                model.isFavorite = false
            } else {
                try await persistenceService.saveFavorite(movie: movie)
                model.isFavorite = true
            }
        } catch {
            print("Error toggling favorite: \(error.localizedDescription)")
        }
    }
    
    private func checkFavorite() async {
        do {
            model.isFavorite = try await persistenceService.isFavorite(imdbID: imdbID)
        } catch {
            print("Error checking favorite status: \(error.localizedDescription)")
        }
    }
    
    deinit {
        movieDetailTask?.cancel()
    }
}
