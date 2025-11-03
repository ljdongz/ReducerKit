import Testing
import Foundation
@testable import ReducerKit

// MARK: - Observable State Macro Runtime Tests

struct ObservableStateMacroRuntimeTests {

    // MARK: - testSinglePropertyKeyPath

    @ObservableState
    struct SinglePropertyTestState: Equatable {
        var count: Int = 0
    }

    @Test("단일 프로퍼티가 있는 struct의 KeyPath를 추적한다")
    func testSinglePropertyKeyPath() {
        let keyPaths = SinglePropertyTestState._$observableKeyPaths

        #expect(keyPaths.count == 1)
        #expect(keyPaths.contains(\SinglePropertyTestState.count))
    }

    // MARK: - testMultiplePropertiesKeyPath

    @ObservableState
    struct MultiPropertyTestState: Equatable {
        var count: Int = 0
        var name: String = ""
        var active: Bool = false
    }

    @Test("다중 프로퍼티의 KeyPath를 모두 추적한다")
    func testMultiplePropertiesKeyPath() {
        let keyPaths = MultiPropertyTestState._$observableKeyPaths

        #expect(keyPaths.count == 3)
        #expect(keyPaths.contains(\MultiPropertyTestState.count))
        #expect(keyPaths.contains(\MultiPropertyTestState.name))
        #expect(keyPaths.contains(\MultiPropertyTestState.active))
    }

    // MARK: - testHasChangedIgnoresUnchanged

    @ObservableState
    struct UnchangedDetectionTestState: Equatable {
        var count: Int = 0
        var name: String = ""
        var active: Bool = false
    }

    @Test("hasChanged는 변경되지 않은 프로퍼티를 무시한다")
    func testHasChangedIgnoresUnchanged() {
        let state1 = UnchangedDetectionTestState(count: 5, name: "test", active: true)
        let state2 = UnchangedDetectionTestState(count: 5, name: "test", active: true)

        #expect(!UnchangedDetectionTestState.hasChanged(\UnchangedDetectionTestState.count, from: state1, to: state2))
        #expect(!UnchangedDetectionTestState.hasChanged(\UnchangedDetectionTestState.name, from: state1, to: state2))
        #expect(!UnchangedDetectionTestState.hasChanged(\UnchangedDetectionTestState.active, from: state1, to: state2))
    }

    // MARK: - testKeyPathPropertyAccess

    @ObservableState
    struct KeyPathAccessTestState: Equatable {
        var count: Int = 42
        var name: String = "test"
        var active: Bool = true
    }

    @Test("KeyPath를 통한 프로퍼티 접근이 정확하다")
    func testKeyPathPropertyAccess() {
        let state = KeyPathAccessTestState()

        #expect(state[keyPath: \KeyPathAccessTestState.count] == 42)
        #expect(state[keyPath: \KeyPathAccessTestState.name] == "test")
        #expect(state[keyPath: \KeyPathAccessTestState.active] == true)
    }

    // MARK: - testOptionalPropertyChange

    @ObservableState
    struct OptionalPropertyTestState: Equatable {
        var data: String? = nil
    }

    @Test("Optional 프로퍼티의 nil/값 변경을 감지한다")
    func testOptionalPropertyChange() {
        let nilState = OptionalPropertyTestState(data: nil)
        let valueState = OptionalPropertyTestState(data: "value")

        #expect(OptionalPropertyTestState.hasChanged(\OptionalPropertyTestState.data, from: nilState, to: valueState))
        #expect(OptionalPropertyTestState.hasChanged(\OptionalPropertyTestState.data, from: valueState, to: nilState))
    }

    // MARK: - testVariousTypeChanges

    @ObservableState
    struct VariousTypesTestState: Equatable {
        var int: Int = 0
        var string: String = ""
        var bool: Bool = false
        var double: Double = 0.0
    }

    @Test("다양한 프로퍼티 타입의 변경을 감지한다")
    func testVariousTypeChanges() {
        let state1 = VariousTypesTestState()
        let state2 = VariousTypesTestState(int: 1)
        let state3 = VariousTypesTestState(string: "changed")
        let state4 = VariousTypesTestState(bool: true)
        let state5 = VariousTypesTestState(double: 1.5)

        #expect(VariousTypesTestState.hasChanged(\VariousTypesTestState.int, from: state1, to: state2))
        #expect(VariousTypesTestState.hasChanged(\VariousTypesTestState.string, from: state1, to: state3))
        #expect(VariousTypesTestState.hasChanged(\VariousTypesTestState.bool, from: state1, to: state4))
        #expect(VariousTypesTestState.hasChanged(\VariousTypesTestState.double, from: state1, to: state5))
    }

    // MARK: - testMultiplePropertyChanges

    @ObservableState
    struct MultipleChangesTestState: Equatable {
        var count: Int = 0
        var name: String = ""
    }

    @Test("여러 프로퍼티 변경을 각각 감지한다")
    func testMultiplePropertyChanges() {
        let initial = MultipleChangesTestState(count: 0, name: "initial")

        let countChanged = MultipleChangesTestState(count: 1, name: "initial")
        #expect(MultipleChangesTestState.hasChanged(\MultipleChangesTestState.count, from: initial, to: countChanged))
        #expect(!MultipleChangesTestState.hasChanged(\MultipleChangesTestState.name, from: initial, to: countChanged))

        let nameChanged = MultipleChangesTestState(count: 0, name: "updated")
        #expect(!MultipleChangesTestState.hasChanged(\MultipleChangesTestState.count, from: initial, to: nameChanged))
        #expect(MultipleChangesTestState.hasChanged(\MultipleChangesTestState.name, from: initial, to: nameChanged))

        let bothChanged = MultipleChangesTestState(count: 1, name: "updated")
        #expect(MultipleChangesTestState.hasChanged(\MultipleChangesTestState.count, from: initial, to: bothChanged))
        #expect(MultipleChangesTestState.hasChanged(\MultipleChangesTestState.name, from: initial, to: bothChanged))
    }

    // MARK: - testComplexPropertyTypes

    @ObservableState
    struct ComplexTypesTestState: Equatable {
        var intValue: Int = 0
        var stringValue: String = ""
        var boolValue: Bool = false
        var doubleValue: Double = 0.0
        var arrayValue: [Int] = []
        var optionalValue: String? = nil
    }

    @Test("프로퍼티 타입이 다양해도 정상 동작한다")
    func testComplexPropertyTypes() {
        let keyPaths = ComplexTypesTestState._$observableKeyPaths

        #expect(keyPaths.count == 6)
        #expect(keyPaths.contains(\ComplexTypesTestState.intValue))
        #expect(keyPaths.contains(\ComplexTypesTestState.stringValue))
        #expect(keyPaths.contains(\ComplexTypesTestState.boolValue))
        #expect(keyPaths.contains(\ComplexTypesTestState.doubleValue))
        #expect(keyPaths.contains(\ComplexTypesTestState.arrayValue))
        #expect(keyPaths.contains(\ComplexTypesTestState.optionalValue))
    }
}
