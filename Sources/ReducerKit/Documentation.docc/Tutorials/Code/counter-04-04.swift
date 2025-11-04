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

    @Test("numberFactButtonTapped 액션은 로딩을 시작한다")
    func testNumberFactButtonTapped() {
        var state = CounterReducer.State(count: 7, isLoading: false)
        let reducer = CounterReducer()

        let effect = reducer.reduce(into: &state, action: .numberFactButtonTapped)

        #expect(state.isLoading == true)
        // Effect가 .run인지 확인
        if case .run = effect {
            // 성공
        } else {
            Issue.record("Effect should be .run")
        }
    }
}
