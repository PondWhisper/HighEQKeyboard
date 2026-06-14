import UIKit
import MobileCoreServices
import UniformTypeIdentifiers
import GoogleGenerativeAI

class ActionViewController: UIViewController {

    @IBOutlet weak var textView: UITextView!
    
    // ✅ 已清理：使用官方 SDK + 稳定免费的 1.5 Flash 模型
    let model = GenerativeModel(name: "gemini-1.5-flash", apiKey: "<GEMINI_API_KEY_FROM_BACKEND_OR_CONFIG>")

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 界面简单美化
        self.textView.layer.cornerRadius = 10
        self.textView.textContainerInset = UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)
    
        // 获取选中的文字
        guard let item = self.extensionContext?.inputItems.first as? NSExtensionItem,
              let provider = item.attachments?.first else { return }
        
        if provider.hasItemConformingToTypeIdentifier(UTType.text.identifier) {
            provider.loadItem(forTypeIdentifier: UTType.text.identifier, options: nil) { [weak self] (content, error) in
                DispatchQueue.main.async {
                    if let text = content as? String {
                        self?.textView.text = "正在思考如何高情商回复..."
                        self?.askGemini(text: text)
                    }
                }
            }
        }
    }
    
    // 核心逻辑
    func askGemini(text: String) {
        Task {
            let prompt = "你是一个高情商专家。请把这句话改写得更得体、幽默。直接给3个选项，不要其他废话。原文：\(text)"
            
            do {
                let response = try await model.generateContent(prompt)
                if let output = response.text {
                    DispatchQueue.main.async {
                        self.textView.text = output
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.textView.text = "暂无建议 (网络或配额限制)"
                }
            }
        }
    }

    @IBAction func done() {
        // 点击 Done 自动复制内容
        if let result = textView.text {
            UIPasteboard.general.string = result
        }
        self.extensionContext?.completeRequest(returningItems: [], completionHandler: nil)
    }
}
