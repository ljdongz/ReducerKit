import Testing
import ReducerKit

@Suite("Counter Reducer Tests")
struct CounterReducerTests {
    @Test("증가 액션은 count를 1 증가시킨다")
    func testIncrement() {
        var state = CounterReducer.State(count: 0)
        let reducer = CounterReducer()

        let effect = reducer.reduce(into: &state, action: .increment)

        #expect(state.count == 1)
        #expect(effect == .none)
    }

    @Test("감소 액션은 count를 1 감소시킨다")
    func testDecrement() {
        var state = CounterReducer.State(count: 5)
        let reducer = CounterReducer()

        let effect = reducer.reduce(into: &state, action: .decrement)

        #expect(state.count == 4)
        #expect(effect == .none)
    }
}
