public let stableDwmacAppId: String = "io.github.enne-yuug.dwmac"
#if DEBUG
    public let dwmacAppId: String = "io.github.enne-yuug.dwmac.debug"
    public let dwmacAppName: String = "Dwmac-Debug"
#else
    public let dwmacAppId: String = stableDwmacAppId
    public let dwmacAppName: String = "Dwmac"
#endif
