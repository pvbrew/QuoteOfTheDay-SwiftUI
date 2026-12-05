//
//  TestError.swift
//  QuoteOfTheDay-SwiftUITests
//
//  Created by Panagiotis Vakalis on 5/12/26.
//

import Foundation
import ComposableArchitecture

struct TestError: LocalizedError, Equatable {
	var errorDescription: String? {
		"Test error"
	}
}
