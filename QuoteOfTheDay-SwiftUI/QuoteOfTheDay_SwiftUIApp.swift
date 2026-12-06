//
//  QuoteOfTheDay_SwiftUIApp.swift
//  QuoteOfTheDay-SwiftUI
//
//  Created by Panagiotis Vakalis on 25/9/26.
//

import SwiftUI
import ComposableArchitecture

@main
struct QuoteOfTheDay_SwiftUIApp: App {
	static let store = Store(initialState: QuoteFeature.State()) {
		QuoteFeature()
	}
	
    var body: some Scene {
        WindowGroup {
			MainView(store: QuoteOfTheDay_SwiftUIApp.store)
        }
    }
}
