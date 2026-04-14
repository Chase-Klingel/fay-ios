import Testing
@testable import fay

@Suite("ViewState")
struct ViewStateTests {

    @Test("isLoading is true only in loading state")
    func isLoading() {
        #expect(ViewState<String>.idle.isLoading == false)
        #expect(ViewState<String>.loading.isLoading == true)
        #expect(ViewState<String>.loaded("x").isLoading == false)
        #expect(ViewState<String>.failed(NetworkError.noConnection).isLoading == false)
    }

    @Test("value returns payload only when loaded")
    func value() {
        #expect(ViewState<Int>.idle.value == nil)
        #expect(ViewState<Int>.loading.value == nil)
        #expect(ViewState<Int>.loaded(42).value == 42)
        #expect(ViewState<Int>.failed(NetworkError.noConnection).value == nil)
    }

    @Test("error returns error only when failed")
    func error() {
        #expect(ViewState<Int>.idle.error == nil)
        #expect(ViewState<Int>.loading.error == nil)
        #expect(ViewState<Int>.loaded(1).error == nil)

        let err = NetworkError.noConnection
        let state = ViewState<Int>.failed(err)
        #expect(state.error != nil)
    }
}
