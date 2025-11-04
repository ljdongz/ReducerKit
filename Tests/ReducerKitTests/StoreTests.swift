//
//  StoreTests.swift
//  ReducerKit
//
//  Created by ReducerKit on 11/4/25.
//

import Testing
import Foundation
@testable import ReducerKit

@Suite("Store 테스트")
struct StoreTests {

    // MARK: - Test Fixtures
    struct TestReducer: Reducer {
        @ObservableState
        struct State: Equatable {
            var count: Int = 0
            var text: String = ""
            var isLoading: Bool = false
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

    // MARK: - Core Store Tests

    @Test("dynamicMemberLookup을 통해 KeyPath 기반 프로퍼티 접근 가능")
    @MainActor
    func dynamicMemberLookupAccess() async throws {
        let store = Store(
            initialState: TestReducer.State(count: 42, text: "test"),
            reducer: TestReducer()
        )

        // ReducerKit 핵심 기능: dynamicMemberLookup을 통한 개별 프로퍼티 접근
        // 이를 통해 KeyPath 기반 세밀한 관찰이 가능
        #expect(store.count == 42)
        #expect(store.text == "test")
        #expect(store.isLoading == false)
    }

    @Test("Store는 액션을 순차적으로 처리하고 상태를 올바르게 유지")
    @MainActor
    func highVolumeSequentialActions() async throws {
        let store = Store(
            initialState: TestReducer.State(),
            reducer: TestReducer()
        )

        // 대량의 액션을 순차적으로 처리하고 상태를 올바르게 유지하는지 검증
        for _ in 0..<1000 {
            store.send(.increment)
        }

        #expect(store.count == 1000)
    }

    @Test("변경된 프로퍼티의 ObservableVersion만 업데이트된다")
    @MainActor
    func observableVersionSelectiveUpdate() async throws {
        let store = Store(
            initialState: TestReducer.State(),
            reducer: TestReducer()
        )

        // ObservableVersion 활성화 (접근을 통해)
        _ = store.count
        _ = store.text

        // 초기 버전 저장
        let countVersionBefore = store.observableVersions[AnyHashable(\TestReducer.State.count)]?.value
        let textVersionBefore = store.observableVersions[AnyHashable(\TestReducer.State.text)]?.value

        // count만 변경하는 액션
        store.send(.increment)

        // count의 버전은 증가, text의 버전은 유지
        let countVersionAfter = store.observableVersions[AnyHashable(\TestReducer.State.count)]?.value
        let textVersionAfter = store.observableVersions[AnyHashable(\TestReducer.State.text)]?.value

        #expect(countVersionAfter == countVersionBefore! + 1)
        #expect(textVersionAfter == textVersionBefore)
    }
}
