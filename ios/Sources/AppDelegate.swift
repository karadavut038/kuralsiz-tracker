import UIKit
import WebKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let w = UIWindow(frame: UIScreen.main.bounds)
        w.rootViewController = WebViewController()
        w.backgroundColor = WebViewController.bg
        w.makeKeyAndVisible()
        window = w
        return true
    }
}

/// Arayüz (web klasörü) bu ekranda çalışır. İnternet istekleri ve kayıt işleri
/// Swift tarafında yapılır, böylece tarayıcı kısıtlamalarına takılmaz.
final class WebViewController: UIViewController, WKScriptMessageHandlerWithReply, WKNavigationDelegate {
    static let bg = UIColor(red: 7/255, green: 9/255, blue: 15/255, alpha: 1)
    private var webView: WKWebView!
    private let storeKey = "kuralsiz.cfg"

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func loadView() {
        let config = WKWebViewConfiguration()
        config.userContentController.addScriptMessageHandler(self, contentWorld: .page, name: "bridge")

        webView = WKWebView(frame: .zero, configuration: config)
        webView.isOpaque = false
        webView.backgroundColor = Self.bg
        webView.scrollView.backgroundColor = Self.bg
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.bounces = false
        webView.navigationDelegate = self
        view = webView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        guard let dir = Bundle.main.url(forResource: "web", withExtension: nil) else { return }
        let index = dir.appendingPathComponent("index.html")
        webView.loadFileURL(index, allowingReadAccessTo: dir)
    }

    // Dış bağlantıları Safari'de aç
    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if let url = action.request.url, action.navigationType == .linkActivated,
           url.scheme == "http" || url.scheme == "https" {
            UIApplication.shared.open(url)
            decisionHandler(.cancel)
            return
        }
        decisionHandler(.allow)
    }

    // JS → Swift köprüsü
    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage,
                               replyHandler: @escaping (Any?, String?) -> Void) {
        guard let body = message.body as? [String: Any], let op = body["op"] as? String else {
            replyHandler(nil, "geçersiz istek"); return
        }
        switch op {
        case "load":
            replyHandler(UserDefaults.standard.string(forKey: storeKey), nil)
        case "save":
            UserDefaults.standard.set(body["value"] as? String, forKey: storeKey)
            replyHandler(true, nil)
        case "paste":
            replyHandler(UIPasteboard.general.string ?? "", nil)
        case "http":
            guard let s = body["url"] as? String, let url = URL(string: s) else {
                replyHandler(nil, "geçersiz adres"); return
            }
            var req = URLRequest(url: url)
            req.timeoutInterval = 25
            (body["headers"] as? [String: String])?.forEach { req.setValue($0.value, forHTTPHeaderField: $0.key) }
            URLSession.shared.dataTask(with: req) { data, resp, err in
                DispatchQueue.main.async {
                    if let err = err { replyHandler(nil, err.localizedDescription); return }
                    let status = (resp as? HTTPURLResponse)?.statusCode ?? 0
                    let text = data.flatMap { String(data: $0, encoding: .utf8) } ?? ""
                    replyHandler(["status": status, "body": text], nil)
                }
            }.resume()
        default:
            replyHandler(nil, "bilinmeyen işlem")
        }
    }
}
