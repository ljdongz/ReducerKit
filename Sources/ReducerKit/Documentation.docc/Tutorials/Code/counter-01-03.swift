import ReducerKit

struct CounterReducer: Reducer {
    @ObservableState
    struct State: Equatable {
        var count: Int = 0
    }
}
