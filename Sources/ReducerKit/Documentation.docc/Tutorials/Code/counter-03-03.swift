import ReducerKit

struct CounterReducer: Reducer {
    @ObservableState
    struct State: Equatable {
        var count: Int = 0
        var isLoading: Bool = false
        var numberFact: String?
    }

    enum Action: Sendable {
        case increment
        case decrement
        case numberFactButtonTapped
        case numberFactResponse(String)
    }

    func reduce(into state: inout State, action: Action) -> Effect<Action> {
        switch action {
        case .increment:
            state.count += 1
            return .none

        case .decrement:
            state.count -= 1
            return .none

        case .numberFactButtonTapped:
            state.isLoading = true
            return .run { send in
                // 네트워크 요청 코드가 여기에 들어갑니다
            }
        }
    }
}
