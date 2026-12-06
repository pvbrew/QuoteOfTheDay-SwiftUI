//
//  ModelContainerKey.swift
//  QuoteOfTheDay-SwiftUI
//
//  Created by Panagiotis Vakalis on 6/12/26.
//

import ComposableArchitecture
import SwiftData

enum ModelContainerKey: DependencyKey {
	static let liveValue = ModelContainer.shared
	static var testValue: ModelContainer {
		try! ModelContainer(
			for: FavouriteQuote.self,
			configurations: ModelConfiguration(isStoredInMemoryOnly: true)
		)
	}
}

extension DependencyValues {
	var modelContainer: ModelContainer {
		get {
			self[ModelContainerKey.self]
		}
		set {
			self[ModelContainerKey.self] = newValue
		}
	}
}
