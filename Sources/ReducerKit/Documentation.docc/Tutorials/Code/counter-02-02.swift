import SwiftUI
import ReducerKit

struct CounterView: View {
    @State private var store = Store(
        initialState: CounterReducer.State(),
        reducer: CounterReducer()
    )

    var body: some View {
        Text("Counter")
    }
}
