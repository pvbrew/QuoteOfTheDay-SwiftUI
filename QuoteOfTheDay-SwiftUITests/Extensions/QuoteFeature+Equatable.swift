//
//  QuoteFeature+Equatable.swift
//  QuoteOfTheDay-SwiftUITests
//
//  Created by Panagiotis Vakalis on 5/12/26.
//

@testable import QuoteOfTheDay_SwiftUI

extension QuoteFeature.State: @retroactive Equatable {
	public static func == (lhs: QuoteFeature.State, rhs: QuoteFeature.State) -> Bool {
		lhs.loadState == rhs.loadState
		&& lhs.isFavourite == rhs.isFavourite
		&& lhs.didToggle == rhs.didToggle
		&& lhs.favourites == rhs.favourites
		&& lhs.alert == rhs.alert
	}
}

extension QuoteFeature.Action.Alert: @retroactive Equatable {}

extension QuoteFeature.LoadState: @retroactive Equatable {
	public static func == (lhs: QuoteFeature.LoadState, rhs: QuoteFeature.LoadState) -> Bool {
		switch (lhs, rhs) {
		case (.loading, .loading):
			true
		case (.loaded(let lhsQuote), .loaded(let rhsQuote)):
			lhsQuote == rhsQuote
		case (.failed(let lhsMessage), .failed(let rhsMessage)):
			lhsMessage == rhsMessage
		default:
			false
		}
	}
}
