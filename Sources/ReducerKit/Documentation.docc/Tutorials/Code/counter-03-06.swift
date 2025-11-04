import ReducerKit
import Foundation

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
            return .run { [count = state.count] send in
                do {
                    let url = URL(string: "http://numbersapi.com/\(count)")!
                    let (data, _) = try await URLSession.shared.data(from: url)
                    let fact = String(decoding: data, as: UTF8.self)
                    await send(.numberFactResponse(fact))
                } catch {
                    await send(.numberFactResponse("Failed to load fact: \(error.localizedDescription)"))
                }
            }

        case .numberFactResponse(let fact):
            state.isLoading = false
            state.numberFact = fact
            return .none
        }
    }
}
