import UIKit

class KeyboardViewController: UIInputViewController {
    // Replace with your own App Group ID enabled on BOTH targets in Xcode
    private let appGroupID = "group.com.yourname.twowaytranslator"
    private let photoFileName = "keyboard_bg.jpg"
    private let themeIndexKey = "keyboard_theme_index"

    private let backgroundImageView = UIImageView()
    private let backgroundGradient = CAGradientLayer()
    private let dimOverlay = UIView()

    private let statusLabel = UILabel()
    private let confirmLabel = UILabel()
    private let langButton = UIButton(type: .system)
    private let themeButton = UIButton(type: .system)
    private let copyButton = UIButton(type: .system)
    private let translateButton = UIButton(type: .system)
    private let shiftButton = UIButton(type: .system)
    private let modeButton = UIButton(type: .system)
    private let globeButton = UIButton(type: .system)

    private let mainStack = UIStackView()
    private let keysStack = UIStackView()
    private let confirmBanner = UIStackView()

    private var letterButtons: [UIButton] = []
    private var isShifted = false
    private var isSymbolsMode = false
    private var themeIndex = 0

    private let defaultThemes: [(name: String, colors: [CGColor])] = [
        ("Midnight", [UIColor(red: 0.06, green: 0.09, blue: 0.16, alpha: 1).cgColor, UIColor(red: 0.12, green: 0.16, blue: 0.27, alpha: 1).cgColor]),
        ("Ocean", [UIColor(red: 0.03, green: 0.18, blue: 0.30, alpha: 1).cgColor, UIColor(red: 0.04, green: 0.42, blue: 0.56, alpha: 1).cgColor]),
        ("Sunset", [UIColor(red: 0.36, green: 0.11, blue: 0.24, alpha: 1).cgColor, UIColor(red: 0.78, green: 0.31, blue: 0.22, alpha: 1).cgColor]),
        ("Forest", [UIColor(red: 0.05, green: 0.20, blue: 0.14, alpha: 1).cgColor, UIColor(red: 0.11, green: 0.38, blue: 0.25, alpha: 1).cgColor]),
        ("Lavender", [UIColor(red: 0.19, green: 0.13, blue: 0.33, alpha: 1).cgColor, UIColor(red: 0.42, green: 0.29, blue: 0.62, alpha: 1).cgColor]),
        ("Crimson", [UIColor(red: 0.25, green: 0.05, blue: 0.09, alpha: 1).cgColor, UIColor(red: 0.56, green: 0.12, blue: 0.18, alpha: 1).cgColor]),
        ("Aurora", [UIColor(red: 0.04, green: 0.22, blue: 0.26, alpha: 1).cgColor, UIColor(red: 0.13, green: 0.52, blue: 0.44, alpha: 1).cgColor]),
        ("Dusk", [UIColor(red: 0.14, green: 0.12, blue: 0.24, alpha: 1).cgColor, UIColor(red: 0.44, green: 0.25, blue: 0.38, alpha: 1).cgColor]),
        ("Amber", [UIColor(red: 0.27, green: 0.16, blue: 0.05, alpha: 1).cgColor, UIColor(red: 0.62, green: 0.39, blue: 0.10, alpha: 1).cgColor]),
        ("Graphite", [UIColor(red: 0.11, green: 0.11, blue: 0.12, alpha: 1).cgColor, UIColor(red: 0.26, green: 0.26, blue: 0.29, alpha: 1).cgColor])
    ]

    private let targets = ["es", "fr", "de", "it", "pt", "zh-CN", "ja", "ko", "ar", "hi", "en"]
    private var targetIndex = 0
    private var pendingTargetIndex: Int?

    private let letterRows = [
        ["q", "w", "e", "r", "t", "y", "u", "i", "o", "p"],
        ["a", "s", "d", "f", "g", "h", "j", "k", "l"],
        ["z", "x", "c", "v", "b", "n", "m"]
    ]

    private let symbolRows = [
        ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"],
        ["-", "/", ":", ";", "(", ")", "$", "&", "@", "\""],
        ["#", "+", "=", "!", "?", ",", "'"]
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        setupBackgroundLayers()

        mainStack.axis = .vertical
        mainStack.spacing = 6
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(mainStack)

        NSLayoutConstraint.activate([
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -4),
            mainStack.topAnchor.constraint(equalTo: view.topAnchor, constant: 6),
            mainStack.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -6),
            view.heightAnchor.constraint(equalToConstant: 248)
        ])

        statusLabel.text = "Type below, then tap Translate"
        statusLabel.font = .systemFont(ofSize: 11, weight: .medium)
        statusLabel.textColor = UIColor(white: 0.88, alpha: 1.0)
        statusLabel.textAlignment = .center
        mainStack.addArrangedSubview(statusLabel)

        setupConfirmBanner()
        mainStack.addArrangedSubview(confirmBanner)

        configureActionButton(langButton, title: "To: \(targets[targetIndex])", bg: UIColor(white: 0.14, alpha: 0.72))
        langButton.addTarget(self, action: #selector(promptLanguageSwitch), for: .touchUpInside)

        configureActionButton(themeButton, title: "BG", bg: UIColor(white: 0.14, alpha: 0.72))
        themeButton.addTarget(self, action: #selector(cycleBackground), for: .touchUpInside)

        configureActionButton(copyButton, title: "Copy", bg: UIColor(white: 0.14, alpha: 0.72))
        copyButton.addTarget(self, action: #selector(copyBeforeCursor), for: .touchUpInside)

        configureActionButton(translateButton, title: "Translate", bg: UIColor(red: 0.15, green: 0.39, blue: 0.92, alpha: 0.90))
        translateButton.addTarget(self, action: #selector(translateBeforeCursor), for: .touchUpInside)

        let toolbar = UIStackView(arrangedSubviews: [langButton, themeButton, copyButton, translateButton])
        toolbar.axis = .horizontal
        toolbar.spacing = 5
        toolbar.distribution = .fillEqually
        toolbar.heightAnchor.constraint(equalToConstant: 32).isActive = true
        mainStack.addArrangedSubview(toolbar)

        keysStack.axis = .vertical
        keysStack.spacing = 6
        mainStack.addArrangedSubview(keysStack)
        rebuildKeyRows()

        let bottomRow = UIStackView()
        bottomRow.axis = .horizontal
        bottomRow.spacing = 6
        bottomRow.heightAnchor.constraint(equalToConstant: 40).isActive = true

        configureActionButton(modeButton, title: "123", bg: UIColor(white: 0.16, alpha: 0.72))
        modeButton.widthAnchor.constraint(equalToConstant: 48).isActive = true
        modeButton.addTarget(self, action: #selector(toggleSymbolsMode), for: .touchUpInside)

        configureActionButton(globeButton, title: "KB", bg: UIColor(white: 0.16, alpha: 0.72))
        globeButton.addTarget(self, action: #selector(handleInputModeList(from:with:)), for: .allTouchEvents)
        globeButton.isHidden = !needsInputModeSwitchKey
        globeButton.widthAnchor.constraint(equalToConstant: 44).isActive = true

        let space = UIButton(type: .system)
        configureActionButton(space, title: "space", bg: UIColor(white: 0.22, alpha: 0.68))
        space.addTarget(self, action: #selector(insertSpace), for: .touchUpInside)

        let period = UIButton(type: .system)
        configureActionButton(period, title: ".", bg: UIColor(white: 0.16, alpha: 0.72))
        period.widthAnchor.constraint(equalToConstant: 38).isActive = true
        period.addTarget(self, action: #selector(insertPeriod), for: .touchUpInside)

        let ret = UIButton(type: .system)
        configureActionButton(ret, title: "return", bg: UIColor(white: 0.16, alpha: 0.72))
        ret.widthAnchor.constraint(equalToConstant: 64).isActive = true
        ret.addTarget(self, action: #selector(insertReturn), for: .touchUpInside)

        bottomRow.addArrangedSubview(modeButton)
        bottomRow.addArrangedSubview(globeButton)
        bottomRow.addArrangedSubview(space)
        bottomRow.addArrangedSubview(period)
        bottomRow.addArrangedSubview(ret)
        mainStack.addArrangedSubview(bottomRow)

        loadSavedBackground()
    }

        override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundGradient.frame = view.bounds
    }

    private func setupBackgroundLayers() {
        backgroundGradient.startPoint = CGPoint(x: 0, y: 0)
        backgroundGradient.endPoint = CGPoint(x: 1, y: 1)
        backgroundGradient.colors = defaultThemes[0].colors
        view.layer.insertSublayer(backgroundGradient, at: 0)

        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backgroundImageView)

        dimOverlay.backgroundColor = UIColor(white: 0.0, alpha: 0.28)
        dimOverlay.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(dimOverlay)

        NSLayoutConstraint.activate([
            backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            dimOverlay.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            dimOverlay.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            dimOverlay.topAnchor.constraint(equalTo: view.topAnchor),
            dimOverlay.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupConfirmBanner() {
        confirmBanner.axis = .horizontal
        confirmBanner.spacing = 6
        confirmBanner.alignment = .center
        confirmBanner.isHidden = true
        confirmBanner.heightAnchor.constraint(equalToConstant: 30).isActive = true

        confirmLabel.font = .systemFont(ofSize: 12, weight: .semibold)
        confirmLabel.textColor = .white

        let cancelBtn = UIButton(type: .system)
        configureActionButton(cancelBtn, title: "Stay", bg: UIColor(white: 0.20, alpha: 0.80))
        cancelBtn.widthAnchor.constraint(equalToConstant: 60).isActive = true
        cancelBtn.addTarget(self, action: #selector(cancelLanguageSwitch), for: .touchUpInside)

        let confirmBtn = UIButton(type: .system)
        configureActionButton(confirmBtn, title: "Switch", bg: UIColor(red: 0.15, green: 0.39, blue: 0.92, alpha: 0.92))
        confirmBtn.widthAnchor.constraint(equalToConstant: 68).isActive = true
        confirmBtn.addTarget(self, action: #selector(confirmLanguageSwitch), for: .touchUpInside)

        confirmBanner.addArrangedSubview(confirmLabel)
        confirmBanner.addArrangedSubview(cancelBtn)
        confirmBanner.addArrangedSubview(confirmBtn)
    }

    private func sharedPhotoURL() -> URL? {
        FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: appGroupID)?
            .appendingPathComponent(photoFileName)
    }

    private func loadSavedBackground() {
        let defaults = UserDefaults(suiteName: appGroupID)
        let savedIdx = defaults?.integer(forKey: themeIndexKey) ?? 0
        if savedIdx >= 0 && savedIdx < defaultThemes.count {
            themeIndex = savedIdx
        }

        if let url = sharedPhotoURL(),
           let data = try? Data(contentsOf: url),
           let image = UIImage(data: data) {
            backgroundImageView.image = image
            backgroundImageView.isHidden = false
            dimOverlay.isHidden = false
            return
        }

        applyDefaultTheme(at: themeIndex, announce: false)
    }

    private func applyDefaultTheme(at index: Int, announce: Bool) {
        themeIndex = index % defaultThemes.count
        backgroundImageView.image = nil
        backgroundImageView.isHidden = true
        dimOverlay.isHidden = true
        backgroundGradient.colors = defaultThemes[themeIndex].colors
        UserDefaults(suiteName: appGroupID)?.set(themeIndex, forKey: themeIndexKey)
        if announce {
            statusLabel.text = "Theme \(themeIndex + 1)/10: \(defaultThemes[themeIndex].name)"
        }
    }

    @objc private func cycleBackground() {
        if let url = sharedPhotoURL(), FileManager.default.fileExists(atPath: url.path) {
            try? FileManager.default.removeItem(at: url)
            applyDefaultTheme(at: 0, announce: true)
            return
        }
        applyDefaultTheme(at: (themeIndex + 1) % defaultThemes.count, announce: true)
    }

    private func rebuildKeyRows() {
        for subview in keysStack.arrangedSubviews {
            keysStack.removeArrangedSubview(subview)
            subview.removeFromSuperview()
        }
        letterButtons.removeAll()

        let activeRows = isSymbolsMode ? symbolRows : letterRows

        for (rowIndex, keys) in activeRows.enumerated() {
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 4
            row.distribution = .fillEqually
            row.heightAnchor.constraint(equalToConstant: 40).isActive = true

            if rowIndex == 2 {
                if isSymbolsMode {
                    row.addArrangedSubview(UIView())
                } else {
                    configureActionButton(shiftButton, title: "Shift", bg: UIColor(white: 0.16, alpha: 0.72))
                    shiftButton.addTarget(self, action: #selector(toggleShift), for: .touchUpInside)
                    row.addArrangedSubview(shiftButton)
                }
            }

            for label in keys {
                let key = makeCharacterKey(label)
                if !isSymbolsMode {
                    letterButtons.append(key)
                }
                row.addArrangedSubview(key)
            }

            if rowIndex == 2 {
                let backspace = UIButton(type: .system)
                configureActionButton(backspace, title: "Del", bg: UIColor(white: 0.16, alpha: 0.72))
                backspace.addTarget(self, action: #selector(deleteChar), for: .touchUpInside)
                row.addArrangedSubview(backspace)
            }

            if rowIndex == 1 && !isSymbolsMode {
                let wrapper = UIStackView(arrangedSubviews: [row])
                wrapper.axis = .horizontal
                wrapper.isLayoutMarginsRelativeArrangement = true
                wrapper.layoutMargins = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
                keysStack.addArrangedSubview(wrapper)
            } else {
                keysStack.addArrangedSubview(row)
            }
        }

        if !isSymbolsMode {
            refreshKeyCaps()
        }
    }

        private func makeCharacterKey(_ label: String) -> UIButton {
        let btn = UIButton(type: .system)
        btn.setTitle(label, for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 18, weight: .regular)
        btn.backgroundColor = UIColor(white: 0.18, alpha: 0.68)
        btn.layer.cornerRadius = 6
        btn.addTarget(self, action: #selector(characterTapped(_:)), for: .touchUpInside)
        return btn
    }

    private func configureActionButton(_ btn: UIButton, title: String, bg: UIColor) {
        btn.setTitle(title, for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 12, weight: .semibold)
        btn.backgroundColor = bg
        btn.layer.cornerRadius = 6
    }

    private func refreshKeyCaps() {
        for btn in letterButtons {
            guard let title = btn.currentTitle else { continue }
            btn.setTitle(isShifted ? title.uppercased() : title.lowercased(), for: .normal)
        }
        shiftButton.backgroundColor = isShifted
            ? UIColor(red: 0.22, green: 0.74, blue: 0.97, alpha: 0.95)
            : UIColor(white: 0.16, alpha: 0.72)
        shiftButton.setTitleColor(isShifted ? .black : .white, for: .normal)
    }

    @objc private func toggleSymbolsMode() {
        isSymbolsMode.toggle()
        modeButton.setTitle(isSymbolsMode ? "ABC" : "123", for: .normal)
        rebuildKeyRows()
    }

    @objc private func promptLanguageSwitch() {
        let baseIndex = pendingTargetIndex ?? targetIndex
        let nextIndex = (baseIndex + 1) % targets.count
        pendingTargetIndex = nextIndex
        confirmLabel.text = "Switch to \(targets[nextIndex])?"
        confirmBanner.isHidden = false
        statusLabel.isHidden = true
    }

    @objc private func cancelLanguageSwitch() {
        pendingTargetIndex = nil
        confirmBanner.isHidden = true
        statusLabel.isHidden = false
    }

    @objc private func confirmLanguageSwitch() {
        if let nextIndex = pendingTargetIndex {
            targetIndex = nextIndex
            langButton.setTitle("To: \(targets[targetIndex])", for: .normal)
            statusLabel.text = "Target language: \(targets[targetIndex])"
        }
        pendingTargetIndex = nil
        confirmBanner.isHidden = true
        statusLabel.isHidden = false
    }

    @objc private func toggleShift() {
        isShifted.toggle()
        refreshKeyCaps()
    }

    @objc private func characterTapped(_ sender: UIButton) {
        guard let ch = sender.currentTitle else { return }
        textDocumentProxy.insertText(ch)
        if !isSymbolsMode && isShifted {
            isShifted = false
            refreshKeyCaps()
        }
    }

    @objc private func insertSpace() {
        textDocumentProxy.insertText(" ")
    }

    @objc private func insertPeriod() {
        textDocumentProxy.insertText(".")
    }

    @objc private func insertReturn() {
        textDocumentProxy.insertText("\n")
    }

    @objc private func deleteChar() {
        textDocumentProxy.deleteBackward()
    }

    @objc private func copyBeforeCursor() {
        guard hasFullAccess else {
            statusLabel.text = "Enable Allow Full Access in iOS Settings"
            return
        }
        guard let text = textDocumentProxy.documentContextBeforeInput, !text.isEmpty else {
            statusLabel.text = "Nothing before cursor to copy"
            return
        }
        UIPasteboard.general.string = text
        statusLabel.text = "Copied text before cursor"
    }

    @objc private func translateBeforeCursor() {
        guard hasFullAccess else {
            statusLabel.text = "Enable Allow Full Access in iOS Settings"
            return
        }
        guard let phrase = textDocumentProxy.documentContextBeforeInput,
              !phrase.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            statusLabel.text = "Nothing before cursor to translate"
            return
        }

        let target = targets[targetIndex]
        var comps = URLComponents()
        comps.scheme = "https"
        comps.host = "api.mymemory.translated.net"
        comps.path = "/get"
        comps.queryItems = [
            URLQueryItem(name: "q", value: String(phrase.prefix(450))),
            URLQueryItem(name: "langpair", value: "Autodetect|\(target)")
        ]
        guard let url = comps.url else { return }

        statusLabel.text = "Translating..."
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let self = self,
                  let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let resp = json["responseData"] as? [String: Any],
                  let translated = resp["translatedText"] as? String,
                  !translated.isEmpty else {
                DispatchQueue.main.async {
                    self?.statusLabel.text = "Translation failed"
                }
                return
            }

            DispatchQueue.main.async {
                for _ in 0..<phrase.count {
                    self.textDocumentProxy.deleteBackward()
                }
                self.textDocumentProxy.insertText(translated)
                self.statusLabel.text = "Translated to \(target)"
            }
        }.resume()
    }
}
