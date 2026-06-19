//
//  FavoritesRepository.swift
//  SwiftUI_CleanArchitecture_Demo
//
//  Created by Muhammad Haroon on 17/06/2026.
//

import CleanArchCore
import Foundation

final class FavoritesRepository: FavoritesRepositoryInterface, @unchecked Sendable {

    // MARK: - Properties

    private let store: UserDefaultsStoreProtocol
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    // MARK: - Lifecycle

    init(store: UserDefaultsStoreProtocol) {
        self.store = store
    }

    // MARK: - Public Methods

    func getFavorites() async throws -> [RepositoryEntity] {
        guard let data = store.data(for: UserDefaultsKey.favorites.rawValue) else {
            return []
        }
        return try decoder.decode([RepositoryEntity].self, from: data)
    }

    func saveFavorite(_ repository: RepositoryEntity) async throws {
        var favorites = try await getFavorites()
        guard !favorites.contains(where: { $0.id == repository.id }) else {
            return
        }
        favorites.append(repository)
        try persist(favorites)
    }

    func removeFavorite(id: Int) async throws {
        var favorites = try await getFavorites()
        favorites.removeAll { $0.id == id }
        try persist(favorites)
    }

    func clearCache() async throws {
        store.removeValue(for: UserDefaultsKey.favorites.rawValue)
    }

    // MARK: - Private Methods

    private func persist(_ favorites: [RepositoryEntity]) throws {
        let data = try encoder.encode(favorites)
        store.set(data, for: UserDefaultsKey.favorites.rawValue)
    }
}
