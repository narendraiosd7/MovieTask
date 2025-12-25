//
//  MovieListItemView.swift
//  MovieTask
//
//  Created by NCS on 25/12/25.
//

import SwiftUI

struct MovieListItemView: View {
    let movie: Movie
    let isFavorite: Bool
    let onTap: () -> Void
    let onFavoriteTap: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: URL(string: movie.poster)) { phase in
                switch phase {
                case .empty: Color.gray.opacity(0.3)
                case .success(let image): image.resizable().scaledToFill()
                default: Image(systemName: "film").foregroundColor(.gray)
                }
            }
            .frame(width: 60, height: 90)
            .cornerRadius(4)
            
            VStack(alignment: .leading) {
                Text(movie.title).font(.headline).lineLimit(2)
                Text(movie.year).font(.caption).foregroundColor(.gray)
            }
            
            Spacer()
            
            Button(action: onFavoriteTap) {
                Image(systemName: isFavorite ? "heart.fill" : "heart")
                    .foregroundColor(isFavorite ? .red : .gray)
                    .font(.title3)
                    .scaleEffect(isFavorite ? 1.1 : 1.0)
            }
            .buttonStyle(.plain)
            .animation(.easeInOut(duration: 0.2), value: isFavorite)
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
    }
}
