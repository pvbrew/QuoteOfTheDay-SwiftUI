//
//  QuoteClient.swift
//  QuoteOfTheDay-SwiftUI
//
//  Created by Panagiotis Vakalis on 4/12/26.
//

import ComposableArchitecture

@DependencyClient
struct QuoteClient {
	var randomQuote: () async throws -> Quote
}

extension QuoteClient: DependencyKey {
	static var liveValue: QuoteClient {
		@Dependency(\.apiClient) var apiClient
		return live(apiClient: apiClient)
	}
	static let testValue = QuoteClient()
	static let previewValue = QuoteClient {
		Quote(quote: "Quote", author: "Author")
	}
	
	private static func live(apiClient: APIClientProtocol) -> QuoteClient {
		QuoteClient {
			try await apiClient.getRandomQuote()
		}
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
