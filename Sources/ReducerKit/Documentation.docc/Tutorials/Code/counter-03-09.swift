import SwiftUI
import ReducerKit

struct CounterView: View {
    @State private var store = Store(
        initialState: CounterReducer.State(),
        reducer: CounterReducer()
    )

    var body: some View {
        VStack(spacing: 20) {
            Text("\(store.count)")
                .font(.largeTitle)

            HStack {
                Button("감소") {
                    store.send(.decrement)
                }

                Button("증가") {
                    store.send(.increment)
                }
            }

            Button("Get Number Fact") {
                store.send(.numberFactButtonTapped)
            }

            if store.isLoading {
                ProgressView()
            }

            if let fact = store.numberFact {
                Text(fact)
                    .font(.body)
                    .padding()
            }
        }
        .padding()
    }
}
