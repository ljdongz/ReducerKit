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
}
