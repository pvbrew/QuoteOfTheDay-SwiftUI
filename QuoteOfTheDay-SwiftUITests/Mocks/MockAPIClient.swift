//
//  MockAPIClient.swift
//  QuoteOfTheDay-SwiftUITests
//
//  Created by Panagiotis Vakalis on 6/12/26.
//

@testable import QuoteOfTheDay_SwiftUI

struct MockAPIClient: APIClientProtocol {
	let result: Result<Quote, Error>
	
	func getRandomQuote() async throws -> Quote {
		try result.get()
	}
}
