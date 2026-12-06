//
//  QuoteClientTests.swift
//  QuoteOfTheDay-SwiftUITests
//
//  Created by Panagiotis Vakalis on 6/12/26.
//

import Testing
import ComposableArchitecture
@testable import QuoteOfTheDay_SwiftUI

struct QuoteClientTests {
	@Test func quoteClient_whenAPIClientReturnsAQuote_shouldReturnIt() async throws {
        // Given
		let quoteToReturn = Quote(quote: "Quote", author: "Author")
		let sut = withDependencies { dependencies in
			dependencies.apiClient = MockAPIClient(
				result: .success(quoteToReturn)
			)
		} operation: {
			QuoteClient.liveValue
		}

		// When
		let quote = try await sut.randomQuote()
		
		// Then
		#expect(quote == quoteToReturn)
    }

	@Test func quoteClient_whenAPIClientThrows_shouldPropagateTheError() async throws {
		// Given
		let sut = withDependencies { dependencies in
			dependencies.apiClient = MockAPIClient(
				result: .failure(TestError())
			)
		} operation: {
			QuoteClient.liveValue
		}
		
		// When / Then
		await #expect(throws: TestError.self) {
			try await sut.randomQuote()
		}
	}
}
