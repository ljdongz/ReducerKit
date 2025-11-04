//
//  EffectTests.swift
//  ReducerKit
//
//  Created by ReducerKit on 11/4/25.
//

import Testing
import Foundation
@testable import ReducerKit

@Suite("Effect 테스트")
struct EffectTests {

    // MARK: - Test Fixtures

    enum TestError: Error, Equatable {
        case failed
    }

    struct EffectTestReducer: Reducer {
        @ObservableState
        struct State: Equatable {
            var count: Int = 0
            var messages: [String] = []
            var result: Result<String, TestError>?
        }
        
        enum Action: Sendable {
            case increment
            case appendMessage(String)
            case asyncOperation
            case asyncMultiple
            case asyncWithError(shouldFail: Bool)
            case success(String)
            case failure(TestError)
        }
        
        func reduce(into state: inout State, action: Action) -> Effect<Action> {
            switch action {
            case .increment:
                state.count += 1
                return .none

            case .appendMessage(let message):
                state.messages.append(message)
                return .none

            case .asyncOperation:
                return .run { send in
                    await send(.increment)
                }

            case .asyncMultiple:
                return .run { send in
                    await send(.appendMessage("first"))
                    await send(.appendMessage("second"))
                    await send(.appendMessage("third"))
                }

            case .asyncWithError(let shouldFail):
                return .run { send in
                    do {
                        if shouldFail {
                            throw TestError.failed
                        }
                        await send(.success("Operation completed"))
                    } catch {
                        await send(.failure(.failed))
                    }
                }

            case .success(let message):
                state.result = .success(message)
                return .none

            case .failure(let error):
                state.result = .failure(error)
                return .none
            }
        }
    }

    // MARK: - Core Effect.run Tests

    @Test("Effect.run은 비동기 작업을 실행하고 Send로 액션 전송")
    @MainActor
    func effectRunBasic() async throws {
        let store = Store(
            initialState: EffectTestReducer.State(),
            reducer: EffectTestReducer()
        )

        #expect(store.count == 0)

        store.send(.asyncOperation)

        try await Task.sleep(for: .milliseconds(50))

        #expect(store.count == 1)
    }

    @Test("Effect.run 내에서 여러 액션을 순차적으로 전송")
    @MainActor
    func effectRunMultipleSends() async throws {
        let store = Store(
            initialState: EffectTestReducer.State(),
            reducer: EffectTestReducer()
        )

        #expect(store.messages.isEmpty)

        store.send(.asyncMultiple)

        try await Task.sleep(for: .milliseconds(50))

        #expect(store.messages == ["first", "second", "third"])
    }

    @Test("Effect.run 내 do-catch 블록에서 성공/실패 액션 전송")
    @MainActor
    func effectRunErrorHandling() async throws {
        let store = Store(
            initialState: EffectTestReducer.State(),
            reducer: EffectTestReducer()
        )

        // 성공 케이스
        #expect(store.result == nil)

        store.send(.asyncWithError(shouldFail: false))

        try await Task.sleep(for: .milliseconds(50))

        #expect(store.result == .success("Operation completed"))

        // 실패 케이스
        let store2 = Store(
            initialState: EffectTestReducer.State(),
            reducer: EffectTestReducer()
        )

        store2.send(.asyncWithError(shouldFail: true))

        try await Task.sleep(for: .milliseconds(50))

        #expect(store2.result == .failure(.failed))
    }
}
