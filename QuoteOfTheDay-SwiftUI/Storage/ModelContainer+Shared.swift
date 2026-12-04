//
//  ModelContainer+Shared.swift
//  QuoteOfTheDay-SwiftUI
//
//  Created by Panagiotis Vakalis on 3/12/26.
//

import SwiftData

// TODO: Something temporary. Once all the views moved to TCA, delete it and use the FavouritesClient to instantiate it.
extension ModelContainer {
	nonisolated static let shared: ModelContainer = {
		do {
			return try ModelContainer(for: FavouriteQuote.self)
		} catch {
			fatalError("Failed to create ModelContainer: \(error)")
		}
	}()
}
