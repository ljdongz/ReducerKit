//
//  ObservableStateMacroTests.swift
//  ReducerKit
//
//  Created by ReducerKit on 10/11/25.
//

#if canImport(ReducerKitMacros)
import ReducerKitMacros
import SwiftSyntaxMacrosTestSupport
import Testing

@Suite("ObservableState Macro Tests")
struct ObservableStateMacroTests {

    let macros = ["ObservableState": ObservableStateMacro.self]

    @Test("기본적인 매크로 확장이 정상 동작한다")
    func basicMacroExpansion() {
        assertMacroExpansion(
            """
            @ObservableState
            struct CounterState: Equatable {
                var count: Int = 0
                var isLoading: Bool = false
            }
            """,
            expandedSource: """
            struct CounterState: Equatable {
                var count: Int = 0
                var isLoading: Bool = false
            }

            extension CounterState: ObservableStateProtocol {
                public static var _$observableKeyPaths: [PartialKeyPath<Self>] {
                    [\\Self.count, \\Self.isLoading]
                }

                public static func hasChanged(
                    _ keyPath: PartialKeyPath<Self>,
                    from oldValue: Self,
                    to newValue: Self
                ) -> Bool {
                    switch keyPath {
                            case \\Self.count:
                        return oldValue.count != newValue.count
                    case \\Self.isLoading:
                        return oldValue.isLoading != newValue.isLoading
                    default:
                        return false
                    }
                }
            }
            """,
            macros: macros
        )
    }

    // MARK: - Diagnostic Tests

    @Test("class에 적용 시 에러가 발생한다")
    func macroOnClass() {
        assertMacroExpansion(
            """
            @ObservableState
            class CounterState {
                var count: Int = 0
            }
            """,
            expandedSource: """
            class CounterState {
                var count: Int = 0
            }
            """,
            diagnostics: [
                DiagnosticSpec(
                    message: MacroError.notAStruct.message,
                    line: 1,
                    column: 1
                )
            ],
            macros: macros
        )
    }

    @Test("enum에 적용 시 에러가 발생한다")
    func macroOnEnum() {
        assertMacroExpansion(
            """
            @ObservableState
            enum CounterState {
                case idle
                case loading
            }
            """,
            expandedSource: """
            enum CounterState {
                case idle
                case loading
            }
            """,
            diagnostics: [
                DiagnosticSpec(
                    message: MacroError.notAStruct.message,
                    line: 1,
                    column: 1
                )
            ],
            macros: macros
        )
    }

    @Test("actor에 적용 시 에러가 발생한다")
    func macroOnActor() {
        assertMacroExpansion(
            """
            @ObservableState
            actor CounterState {
                var count: Int = 0
            }
            """,
            expandedSource: """
            actor CounterState {
                var count: Int = 0
            }
            """,
            diagnostics: [
                DiagnosticSpec(
                    message: MacroError.notAStruct.message,
                    line: 1,
                    column: 1
                )
            ],
            macros: macros
        )
    }

    @Test("저장 프로퍼티가 없는 경우 에러가 발생한다")
    func macroWithNoStoredProperties() {
        assertMacroExpansion(
            """
            @ObservableState
            struct CounterState {
                var computedProperty: Int {
                    return 42
                }
            }
            """,
            expandedSource: """
            struct CounterState {
                var computedProperty: Int {
                    return 42
                }
            }
            """,
            diagnostics: [
                DiagnosticSpec(
                    message: MacroError.noStoredProperties.message,
                    line: 1,
                    column: 1
                )
            ],
            macros: macros
        )
    }

    @Test("static 프로퍼티만 있는 경우 에러가 발생한다")
    func macroWithOnlyStaticProperties() {
        assertMacroExpansion(
            """
            @ObservableState
            struct CounterState {
                static var shared: CounterState = .init()
            }
            """,
            expandedSource: """
            struct CounterState {
                static var shared: CounterState = .init()
            }
            """,
            diagnostics: [
                DiagnosticSpec(
                    message: MacroError.noStoredProperties.message,
                    line: 1,
                    column: 1
                )
            ],
            macros: macros
        )
    }
}
#endif
