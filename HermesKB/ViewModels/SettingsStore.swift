import SwiftUI

class SettingsStore: ObservableObject {
    @AppStorage("serverURL") var serverURL: String = "http://192.168.1.100:8765"
    @AppStorage("apiToken") var apiToken: String = ""
    @AppStorage("selectedTab") var selectedTab: Int = 0
    
    var apiService: KBAPIService {
        KBAPIService(baseURL: serverURL, token: apiToken)
    }
    
    var isConfigured: Bool {
        !serverURL.isEmpty && !apiToken.isEmpty
    }
}
