//
//  MemoryManagementTests.swift
//  ReducerKit
//
//  Created by ReducerKit on 11/4/25.
//

import Testing
import Foundation
@testable import ReducerKit

@Suite("Memory Management 테스트")
struct MemoryManagementTests {

    // MARK: - Test Fixtures

    struct TestReducer: Reducer {
        @ObservableState
        struct State: Equatable {
            var count: Int = 0
        }

        enum Action: Sendable {
            case increment
            case neverCompletes
        }
        
        func reduce(into state: inout State, action: Action) -> Effect<Action> {
            switch action {
            case .increment:
                state.count += 1
                return .none

            case .neverCompletes:
                return .run { _ in
                    // 영원히 완료되지 않는 작업
                    try? await Task.sleep(for: .seconds(1000))
                }
            }
        }
    }

    // MARK: - Core Memory Management Tests

    @Test("Store는 참조가 없으면 해제된다")
    @MainActor
    func storeDeallocation() async throws {
        weak var weakStore: Store<TestReducer>?

        do {
            let store = Store(
                initialState: TestReducer.State(),
                reducer: TestReducer()
            )
            weakStore = store

            #expect(weakStore != nil)

            store.send(.increment)
            #expect(store.count == 1)
        }

        // scope를 벗어나면 store 해제
        #expect(weakStore == nil)
    }

    @Test("Effect가 실행 중이어도 Store는 해제 가능하다")
    @MainActor
    func storeDeallocatedWithRunningEffect() async throws {
        weak var weakStore: Store<TestReducer>?

        do {
            let store = Store(
                initialState: TestReducer.State(),
                reducer: TestReducer()
            )
            weakStore = store

            // 영원히 완료되지 않는 Effect
            store.send(.neverCompletes)

            #expect(weakStore != nil)
        }

        // Store는 해제되어야 함 (Send의 weak reference 덕분)
        try await Task.sleep(for: .milliseconds(50))
        #expect(weakStore == nil)
    }
}
