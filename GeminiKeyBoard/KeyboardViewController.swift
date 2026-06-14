import UIKit
import GoogleGenerativeAI

class KeyboardViewController: UIInputViewController {
    
    // ✅ 已清理：确保使用 1.5-flash，避免 429 限速
    let model = GenerativeModel(name: "gemini-1.5-flash", apiKey: "<GEMINI_API_KEY_FROM_BACKEND_OR_CONFIG>")
    
    var suggestionBar: UIScrollView!
    var stackView: UIStackView!
    var debounceTimer: Timer?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    func setupUI() {
        // 创建建议栏容器
        suggestionBar = UIScrollView()
        suggestionBar.backgroundColor = UIColor.systemGray6
        suggestionBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(suggestionBar)
        
        // 创建按钮堆栈
        stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 10
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        suggestionBar.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            suggestionBar.topAnchor.constraint(equalTo: view.topAnchor),
            suggestionBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            suggestionBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            suggestionBar.heightAnchor.constraint(equalToConstant: 45),
            
            stackView.leadingAnchor.constraint(equalTo: suggestionBar.leadingAnchor, constant: 10),
            stackView.trailingAnchor.constraint(equalTo: suggestionBar.trailingAnchor, constant: -10),
            stackView.centerYAnchor.constraint(equalTo: suggestionBar.centerYAnchor)
        ])
    }

    override func textDidChange(_ textInput: UITextInput?) {
        super.textDidChange(textInput)
        
        // 防抖动：用户停止打字 0.8秒 后再请求，节省资源
        debounceTimer?.invalidate()
        debounceTimer = Timer.scheduledTimer(withTimeInterval: 0.8, repeats: false) { [weak self] _ in
            self?.fetchSuggestions()
        }
    }
    
    func fetchSuggestions() {
        guard let proxy = textDocumentProxy as? UITextDocumentProxy,
              let context = proxy.documentContextBeforeInput, context.count > 1 else { return }
          
        Task {
            let prompt = "用户输入：'\(context)'。请给出3个简短的高情商中文回复建议，用|分隔。不要其他文字。"
            
            do {
                let response = try await model.generateContent(prompt)
                if let parts = response.text?.components(separatedBy: "|") {
                    DispatchQueue.main.async { self.updateUI(with: parts) }
                }
            } catch {
                // 此时不打扰用户，保持静默
            }
        }
    }
    
    func updateUI(with suggestions: [String]) {
        stackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for text in suggestions {
            let btn = UIButton(type: .system)
            btn.setTitle(text.trimmingCharacters(in: .whitespacesAndNewlines), for: .normal)
            btn.backgroundColor = .white
            btn.layer.cornerRadius = 8
            btn.contentEdgeInsets = UIEdgeInsets(top: 5, left: 10, bottom: 5, right: 10)
            btn.addTarget(self, action: #selector(tapped(_:)), for: .touchUpInside)
            stackView.addArrangedSubview(btn)
        }
    }
    
    @objc func tapped(_ sender: UIButton) {
        let proxy = textDocumentProxy as? UITextDocumentProxy
        proxy?.insertText(sender.title(for: .normal) ?? "")
    }
}
