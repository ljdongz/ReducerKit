//
//  ReducerTests.swift
//  ReducerKit
//
//  Created by ReducerKit on 11/4/25.
//

import Testing
import Foundation
@testable import ReducerKit

@Suite("Reducer 테스트")
struct ReducerTests {

    // MARK: - Test Fixtures

    struct TestReducer: Reducer {
        @ObservableState
        struct State: Equatable {
            var count: Int = 0
        }

        enum Action: Sendable {
            case increment
        }

        func reduce(into state: inout State, action: Action) -> Effect<Action> {
            switch action {
            case .increment:
                state.count += 1
                return .none
            }
        }
    }

    // MARK: - Core Reducer Test

    @Test("Reducer는 결정적 - 같은 입력은 항상 같은 출력을 생성")
    func reducerDeterminism() throws {
        let reducer = TestReducer()

        var state1 = TestReducer.State(count: 0)
        _ = reducer.reduce(into: &state1, action: .increment)

        var state2 = TestReducer.State(count: 0)
        _ = reducer.reduce(into: &state2, action: .increment)

        // 결정적 함수: 같은 입력(count: 0, .increment) → 같은 출력(count: 1)
        #expect(state1 == state2)
        #expect(state1.count == 1)
        #expect(state2.count == 1)
    }
}
