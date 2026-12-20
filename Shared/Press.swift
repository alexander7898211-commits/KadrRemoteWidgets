import AppIntents
import Foundation

struct RemotePress: AppIntent {
    static var title: LocalizedStringResource = "Кнопка пульта"
    static var isDiscoverable: Bool { false }
    static var authenticationPolicy: IntentAuthenticationPolicy { .requiresAuthentication }
    static var openAppWhenRun: Bool { false }
    @available(iOS 27.0, *)
    static var allowedExecutionTargets: IntentExecutionTargets { [.main] }

    @Parameter(title: "Кнопка") var code: Int
    @Parameter(title: "Шаг") var count: Int

    init() {}
    init(_ key: Int, _ steps: Int) { code = key; count = steps }

    func perform() async throws -> some IntentResult {
        #if SIM_TEST && HOST
        UserDefaults.standard.set(code, forKey: "testKey")
        print("CHECK: host handled key", code)
        return .result()
        #elseif HOST
        let sent: Int32 = await withCheckedContinuation { completion in
            KadrAct(Int32(clamping: code), Int32(clamping: count)) { result in
                completion.resume(returning: result)
            }
        }
        guard sent == 1 else { throw ControlError.disconnected }
        return .result()
        #else
        try requireHost()
        return .result()
        #endif
    }

    private func requireHost() throws {
        throw ControlError.disconnected
    }
}
enum ControlError: LocalizedError {
    case disconnected
    var errorDescription: String? { "Открой пульт и проверь подключение к ТВ по Wi-Fi." }
}
#if HOST
extension RemotePress: ForegroundContinuableIntent {}
#endif
