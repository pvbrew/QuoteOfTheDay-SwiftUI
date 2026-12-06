//
//  APIClient+Dependency.swift
//  QuoteOfTheDay-SwiftUI
//
//  Created by Panagiotis Vakalis on 6/12/26.
//

import ComposableArchitecture

private enum APIClientKey: DependencyKey {
	static let liveValue: APIClientProtocol = APIClient()
	static let testValue: APIClientProtocol = UnimplementedAPIClient()
}

extension DependencyValues {
	var apiClient: APIClientProtocol {
		get {
			self[APIClientKey.self]
		}
		set {
			self[APIClientKey.self] = newValue
		}
	}
}

private struct UnimplementedAPIClient: APIClientProtocol {
	func getRandomQuote() async throws -> Quote {
		reportIssue("APIClient.getRandomQuote() is unimplemented")
		throw CancellationError()
	}
}
