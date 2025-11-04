import Testing
import Foundation
@testable import ReducerKit

@Suite("ObservableState 테스트")
struct ObservableStateTests {

    // MARK: - testMultiplePropertiesKeyPath

    @ObservableState
    struct TestState: Equatable {
        var count: Int = 0
        var name: String = ""
    }

    @Test("프로퍼티의 KeyPath를 모두 추적한다")
    func testMultiplePropertiesKeyPath() {
        let keyPaths = TestState._$observableKeyPaths

        #expect(keyPaths.count == 2)
        #expect(keyPaths.contains(\TestState.count))
        #expect(keyPaths.contains(\TestState.name))
    }

    @Test("hasChanged는 변경되지 않은 프로퍼티를 무시한다")
    func testHasChangedIgnoresUnchanged() {
        let state1 = TestState(count: 5, name: "test")
        let state2 = TestState(count: 5, name: "test")

        #expect(!TestState.hasChanged(\TestState.count, from: state1, to: state2))
        #expect(!TestState.hasChanged(\TestState.name, from: state1, to: state2))
    }

    // MARK: - testMultiplePropertyChanges

    @Test("여러 프로퍼티 변경을 각각 감지한다")
    func testMultiplePropertyChanges() {
        let initial = TestState(count: 0, name: "initial")

        let countChanged = TestState(count: 1, name: "initial")
        #expect(TestState.hasChanged(\TestState.count, from: initial, to: countChanged))
        #expect(!TestState.hasChanged(\TestState.name, from: initial, to: countChanged))

        let nameChanged = TestState(count: 0, name: "updated")
        #expect(!TestState.hasChanged(\TestState.count, from: initial, to: nameChanged))
        #expect(TestState.hasChanged(\TestState.name, from: initial, to: nameChanged))

        let bothChanged = TestState(count: 1, name: "updated")
        #expect(TestState.hasChanged(\TestState.count, from: initial, to: bothChanged))
        #expect(TestState.hasChanged(\TestState.name, from: initial, to: bothChanged))
    }
}
