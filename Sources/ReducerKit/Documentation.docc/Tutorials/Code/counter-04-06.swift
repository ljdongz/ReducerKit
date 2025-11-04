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
        if case .run = effect {
            // 성공
        } else {
            Issue.record("Effect should be .run")
        }
    }

    @Test("numberFactResponse 액션은 로딩을 종료하고 데이터를 저장한다")
    func testNumberFactResponse() {
        var state = CounterReducer.State(count: 7, isLoading: true)
        let reducer = CounterReducer()

        let fact = "7 is a prime number"
        let effect = reducer.reduce(into: &state, action: .numberFactResponse(fact))

        #expect(state.isLoading == false)
        #expect(state.numberFact == fact)
        #expect(effect == .none)
    }

    @Test("완전한 플로우 테스트")
    func testCompleteFlow() {
        var state = CounterReducer.State()
        let reducer = CounterReducer()

        // 1. 증가
        _ = reducer.reduce(into: &state, action: .increment)
        #expect(state.count == 1)

        // 2. 증가
        _ = reducer.reduce(into: &state, action: .increment)
        #expect(state.count == 2)

        // 3. 감소
        _ = reducer.reduce(into: &state, action: .decrement)
        #expect(state.count == 1)

        // 4. Number fact 요청
        _ = reducer.reduce(into: &state, action: .numberFactButtonTapped)
        #expect(state.isLoading == true)

        // 5. Number fact 응답
        _ = reducer.reduce(into: &state, action: .numberFactResponse("1 is the first number"))
        #expect(state.isLoading == false)
        #expect(state.numberFact == "1 is the first number")
    }
}
