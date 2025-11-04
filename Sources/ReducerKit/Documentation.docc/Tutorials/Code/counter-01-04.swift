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
}
