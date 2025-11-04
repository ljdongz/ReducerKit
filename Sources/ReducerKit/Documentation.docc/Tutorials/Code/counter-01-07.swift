import ReducerKit

struct CounterReducer: Reducer {
    @ObservableState
    struct State: Equatable {
        var count: Int = 0
    }

    enum Action: Sendable {
        case increment
        case decrement
    }

    func reduce(into state: inout State, action: Action) -> Effect<Action> {
        switch action {
        case .increment:
            state.count += 1
            return .none

        case .decrement:
            state.count -= 1
            return .none
        }
    }
}
