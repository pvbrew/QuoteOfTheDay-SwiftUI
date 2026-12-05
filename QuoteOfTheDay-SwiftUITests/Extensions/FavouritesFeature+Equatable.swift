//
//  FavouritesFeature+Equatable.swift
//  QuoteOfTheDay-SwiftUITests
//
//  Created by Panagiotis Vakalis on 4/12/26.
//

@testable import QuoteOfTheDay_SwiftUI

extension FavouritesFeature.State: @retroactive Equatable {
	public static func == (lhs: FavouritesFeature.State, rhs: FavouritesFeature.State) -> Bool {
		lhs.favourites == rhs.favourites && lhs.alert == rhs.alert
	}
}

extension FavouritesFeature.Action.Alert: @retroactive Equatable {}
