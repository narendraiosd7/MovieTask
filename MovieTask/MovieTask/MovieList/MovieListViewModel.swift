//
//  MovieListViewModel.swift
//  MovieTask
//
//  Created by NCS on 25/12/25.
//

import Foundation
import Combine
import Foundation
import Combine

@MainActor
class MovieListViewModel: ObservableObject {
    @Published var model: MovieListModel = MovieListModel()
    @Published var showDetailView: Bool = false
    
    private let movieService: MovieService
    private let persistenceService: PersistenceService
    private var cancellables = Set<AnyCancellable>()
    
    private var hasFavoritesLoaded = false
    private var lastLoadedPage: Int = 0
    var movieTask: Task<Void, Never>?
    
    init(
        movieService: MovieService = MovieServiceImp(),
        persistenceService: PersistenceService = PersistenceServiceImp()
    ) {
        self.movieService = movieService
        self.persistenceService = persistenceService
        loadFavorites()
    }
    
    func send(_ intent: MovieListIntent) {
        movieTask = Task {
            switch intent {
            case .searchMovies(let query):
                await searchMovies(query: query)
            case .loadNextPage:
                await loadNextPage()
            case .toggleFavorite(let movie):
                await toggleFavorite(movie: movie)
            case .showDetail(let movie):
                showDetail(movie: movie)
            case .clearResults:
                clearResults()
            case .retry:
                if !model.searchQuery.isEmpty {
                    model.currentPage = 1
                    await searchMovies(query: model.searchQuery)
                }
            case .loadFavorites:
                loadFavorites()
            }
        }
    }
    
    
    private func removeDuplicateMovies(_ movies: [Movie]) -> [Movie] {
        var uniqueMovies: [Movie] = []
        var seenIds = Set<String>()
        
        for movie in movies {
            if !seenIds.contains(movie.imdbID) {
                uniqueMovies.append(movie)
                seenIds.insert(movie.imdbID)
            }
        }
        
        return uniqueMovies
    }
    
    private func loadFavorites() {
        guard !hasFavoritesLoaded else { return }
        Task {
            do {
                hasFavoritesLoaded = true
                let favorites = try await persistenceService.getAllFavorites()
                model.favorites = Set(favorites.map { $0.imdbID })
                model.movies = removeDuplicateMovies(favorites)
                model.hasMoreResults = false
            } catch {
                hasFavoritesLoaded = false
                print("Error loading favorites: \(error)")
                model.movies = []
                model.favorites = []
            }
        }
    }
    
    private func searchMovies(query: String) async {
        let trimmedQuery = query.trimmingCharacters(in: .whitespaces)
        
        guard !trimmedQuery.isEmpty, trimmedQuery.isValidSearchQuery() else {
            model.error = NetworkError.invalidResponse
            model.searchQuery = ""
            return
        }
        
        model.searchQuery = trimmedQuery
        model.currentPage = 1
        model.movies = []
        model.isLoading = true
        model.error = nil
        lastLoadedPage = 0
        
        do {
            let movies = try await movieService.searchMovies(query: trimmedQuery, page: 1)
            model.movies = removeDuplicateMovies(movies)
            model.hasMoreResults = movies.count >= 10
            lastLoadedPage = 1
        } catch {
            model.error = error as? NetworkError
        }
        
        model.isLoading = false
    }
    
    
    private func loadNextPage() async {
        guard !model.isLoading &&
                model.hasMoreResults &&
                !model.searchQuery.isEmpty &&
                lastLoadedPage == model.currentPage - 1 else {
            return
        }
        
        model.isLoading = true
        model.currentPage += 1
        
        do {
            let movies = try await movieService.searchMovies(
                query: model.searchQuery,
                page: model.currentPage
            )
            
            if movies.isEmpty {
                model.hasMoreResults = false
            } else {
                model.movies.append(contentsOf: movies)
                model.movies = removeDuplicateMovies(model.movies)
                model.hasMoreResults = movies.count >= 10
                lastLoadedPage = model.currentPage
            }
            
        } catch let error as NetworkError {
            model.error = error
            model.currentPage -= 1
        } catch {
            model.error = .unknown
            model.currentPage -= 1
        }
        
        model.isLoading = false
    }
    
    private func toggleFavorite(movie: Movie) async {
        let isFavorite = model.favorites.contains(movie.imdbID)
        
        do {
            if isFavorite {
                try await persistenceService.removeFavorite(imdbID: movie.imdbID)
                model.favorites.remove(movie.imdbID)
                
                if model.searchQuery.isEmpty {
                    model.movies.removeAll { $0.imdbID == movie.imdbID }
                }
            } else {
                try await persistenceService.saveFavorite(movie: movie)
                model.favorites.insert(movie.imdbID)
                
                if model.searchQuery.isEmpty {
                    model.movies.insert(movie, at: 0)
                }
            }
        } catch {
            model.error = NetworkError.unknown
        }
    }
    
    
    private func showDetail(movie: Movie) {
        model.selectedMovie = movie
        showDetailView = true
    }
    
    private func clearResults() {
        model.movies = []
        model.searchQuery = ""
        model.currentPage = 1
        model.error = nil
        lastLoadedPage = 0
        model.hasMoreResults = true
        hasFavoritesLoaded = false
    }
    
    deinit {
        movieTask?.cancel()
    }
}
