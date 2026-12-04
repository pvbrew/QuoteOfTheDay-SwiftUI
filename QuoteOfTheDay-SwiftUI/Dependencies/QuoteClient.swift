//
//  QuoteClient.swift
//  QuoteOfTheDay-SwiftUI
//
//  Created by Panagiotis Vakalis on 4/12/26.
//

import ComposableArchitecture

// TODO: Add unit tests
@DependencyClient
struct QuoteClient {
	var randomQuote: () async throws -> Quote
}

extension QuoteClient: DependencyKey {
	static let liveValue = QuoteClient {
		try await APIClient().getRandomQuote()
	}
	static let testValue = QuoteClient()
	static let previewValue = QuoteClient {
		Quote(quote: "Quote", author: "Author")
	}
}

extension DependencyValues {
	var quoteClient: QuoteClient {
		get {
			self[QuoteClient.self]
		}
		set {
			self[QuoteClient.self] = newValue
		}
	}
}
