//
//  ViewController.swift
//  WebsiteFilter
//
//  Created by a.drobot on 20.11.2024.
//

import UIKit
import WebKit

class MainViewController: UIViewController{
    
    private let urlTextField = UITextField()
    private let clearButton = UIButton()
    private let searchButton = UIButton()
    private let filterButton = UIButton()
    private let browserView = WKWebView()
    private let backButton = UIButton()
    private let forwardButton = UIButton()
    private let navigationView = UIView()
    private let errorView = UIView()
    private var rules: [String] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .systemBackground
        setupSearchButton()
        setupUrlTextField()
        setupNavigationButtons()
        setupWebKitView()
        setupFilterButton()
        
        if let rulesArray = UserDefaults.standard.object(forKey: "Rules") as? [String] {
            self.rules = rulesArray
        }
        
    }
    
    @objc func clearButtonTapped() {
        urlTextField.text = ""
    }
    
    @objc func searchButtontapped() {
        isValidUrl()
    }
    
    @objc private func goBackTapped() {
        if browserView.canGoBack {
            browserView.goBack()
        }
    }

    @objc private func goForwardTapped() {
        if browserView.canGoForward {
            browserView.goForward()
        }
    }
    
    @objc private func closeErrorPopupButtonTapped() {
        errorView.isHidden = true
    }
    
    func didUpdateRules(_ rules: [String]) {
        self.rules = rules
    }
    
    private func loadRequest(url: URL) {
        urlTextField.resignFirstResponder()
        let request = URLRequest(url: url)
        browserView.load(request)
    }
    
    private func setupUrlTextField() {
        urlTextField.placeholder = "Enter URL"
        urlTextField.translatesAutoresizingMaskIntoConstraints = false
        urlTextField.borderStyle = .roundedRect
        urlTextField.autocorrectionType = .no
        urlTextField.keyboardAppearance = .default
        urlTextField.delegate = self
        
        view.addSubview(urlTextField)
        
        NSLayoutConstraint.activate([
            urlTextField.leftAnchor.constraint(equalTo: view.leftAnchor, constant: 16),
            urlTextField.rightAnchor.constraint(equalTo: searchButton.leftAnchor, constant: -16),
            urlTextField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor)
        ])
        
        clearButton.setImage(UIImage(systemName: "xmark.circle"), for: .normal)
        clearButton.tintColor = .systemRed
        clearButton.translatesAutoresizingMaskIntoConstraints = false
        clearButton.addTarget(self, action: #selector (clearButtonTapped), for: .touchUpInside)
        
        urlTextField.rightView = clearButton
        urlTextField.rightViewMode = .whileEditing
    }
    
    private func setupSearchButton() {
        searchButton.setTitle("Go", for: .normal)
        searchButton.backgroundColor = .systemBlue
        searchButton.layer.cornerRadius = 8
        searchButton.translatesAutoresizingMaskIntoConstraints = false
        searchButton.addTarget(self, action: #selector(searchButtontapped), for: .touchUpInside)
        
        view.addSubview(searchButton)
        
        NSLayoutConstraint.activate([
            searchButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            searchButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchButton.widthAnchor.constraint(equalToConstant: 50),
        ])
    }
    
    private func setupFilterButton() {
        filterButton.translatesAutoresizingMaskIntoConstraints = false
        filterButton.addTarget(self, action: #selector (filterButtonTapped), for: .touchUpInside)
        
        var config = UIButton.Configuration.filled()
        config.image = UIImage(systemName: "gear.circle.fill")
        config.baseForegroundColor = .darkGray
        config.baseBackgroundColor = .white
        filterButton.configuration = config
        
        view.addSubview(filterButton)
        
        NSLayoutConstraint.activate([
            filterButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            filterButton.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -16)
        ])
    }
    
    private func setupNavigationButtons() {
        navigationView.translatesAutoresizingMaskIntoConstraints = false
        navigationView.backgroundColor = .white
        view.addSubview(navigationView)
        
        NSLayoutConstraint.activate([
            navigationView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            navigationView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            navigationView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            navigationView.heightAnchor.constraint(equalToConstant: 55),
            ])
        
        backButton.translatesAutoresizingMaskIntoConstraints = false
        backButton.addTarget(self, action: #selector (goBackTapped), for: .touchUpInside)
        
        var backButtonconfig = UIButton.Configuration.filled()
        backButtonconfig.image = UIImage(systemName: "arrowshape.backward.circle.fill")
        backButtonconfig.baseForegroundColor = .darkGray
        backButtonconfig.baseBackgroundColor = .white
        
        backButton.configuration = backButtonconfig
        view.addSubview(backButton)
        
        NSLayoutConstraint.activate([
            backButton.leftAnchor.constraint(equalTo: view.leftAnchor, constant: 16),
            backButton.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -16),
        ])
        
        forwardButton.translatesAutoresizingMaskIntoConstraints = false
        forwardButton.addTarget(self, action: #selector(goForwardTapped), for: .touchUpInside)
        
        var forwardButtonConfig = UIButton.Configuration.filled()
        forwardButtonConfig.image = UIImage(systemName: "arrowshape.forward.circle.fill")
        forwardButtonConfig.baseForegroundColor = .darkGray
        forwardButtonConfig.baseBackgroundColor = .white
        
        forwardButton.configuration = forwardButtonConfig
        view.addSubview(forwardButton)
        
        NSLayoutConstraint.activate([
            forwardButton.rightAnchor.constraint(equalTo: view.rightAnchor, constant: -16),
            forwardButton.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -16),
        ])
    }
    
    private func showUrlErrorView() {
        errorView.backgroundColor = .systemMint
        errorView.isHidden = false
        errorView.layer.cornerRadius = 16
        errorView.layer.masksToBounds = true
        errorView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(errorView)
        
        NSLayoutConstraint.activate([
            errorView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            errorView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            errorView.topAnchor.constraint(equalTo: view.topAnchor),
            errorView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        let errorDescriptionLabel = UILabel()
        errorDescriptionLabel.text = "Entered url \(urlTextField.text ?? "") is blocked in the URL filter.\nPlease  enter another url."
        errorDescriptionLabel.font = .systemFont(ofSize: 22, weight: .bold)
        errorDescriptionLabel.textColor = .white
        errorDescriptionLabel.textAlignment = .center
        errorDescriptionLabel.numberOfLines = 0
        errorDescriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        
        errorView.addSubview(errorDescriptionLabel)
        
        NSLayoutConstraint.activate([
            errorDescriptionLabel.leadingAnchor.constraint(equalTo: errorView.leadingAnchor, constant: 16),
            errorDescriptionLabel.trailingAnchor.constraint(equalTo: errorView.trailingAnchor, constant: -16),
            errorDescriptionLabel.centerYAnchor.constraint(equalTo: errorView.centerYAnchor)
        ])
        
        let closeErrorPopupButton = UIButton(type: .system)
        closeErrorPopupButton.translatesAutoresizingMaskIntoConstraints = false
        closeErrorPopupButton.addTarget(self, action: #selector(closeErrorPopupButtonTapped), for: .touchUpInside)
        
        var closeButtonConfig = UIButton.Configuration.filled()
        closeButtonConfig.image = UIImage(systemName: "xmark.circle")
        closeButtonConfig.baseForegroundColor = .black
        closeButtonConfig.baseBackgroundColor = .systemMint
        
        closeErrorPopupButton.configuration = closeButtonConfig
        
        errorView.addSubview(closeErrorPopupButton)
        
        NSLayoutConstraint.activate([
            closeErrorPopupButton.trailingAnchor.constraint(equalTo: errorView.trailingAnchor, constant: -16),
            closeErrorPopupButton.topAnchor.constraint(equalTo: errorView.safeAreaLayoutGuide.topAnchor),
        ])
    }
    
    private func isValidUrl() {
        let url = urlTextField.text ?? ""
        
        if rules.contains(url) {
            showUrlErrorView()
        } else {
            if let url = URL(string: "https://\(urlTextField.text!.lowercased())") {
                loadRequest(url: url)
            }
        }
    }

}

extension MainViewController: UITextFieldDelegate {
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        let textRange = Range(range, in: currentText)
        let updatedText = currentText.replacingCharacters(in: textRange!, with: string)
        
        if updatedText.count == 1 {
            textField.text = updatedText.lowercased()
            return false
        }
        
        let allowedCharactersPattern = "^[a-z0-9.-]*$"
        
        let regex = try! NSRegularExpression(pattern: allowedCharactersPattern)
        
        if regex.firstMatch(in: string, options: [], range: NSRange(location: 0, length: string.count)) != nil {
            return true
        } else {
            return false
        }
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        guard let urlString = textField.text, let url = URL(string: urlString) else {
            return false
        }
        loadRequest(url: url)
        return true
    }
}

extension MainViewController: WKNavigationDelegate {
    
    private func setupWebKitView() {
        browserView.navigationDelegate = self
        browserView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(browserView)
        NSLayoutConstraint.activate([
            browserView.topAnchor.constraint(equalTo: searchButton.bottomAnchor, constant: 8),
            browserView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            browserView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            browserView.bottomAnchor.constraint(equalTo: navigationView.topAnchor)
        ])
    }
}

extension MainViewController:  FilterTableDelegate{
    
    @objc func filterButtonTapped() {
        let filterVC = FilterTableViewController()
        filterVC.delegate = self
        present(filterVC, animated: true)
    }
}

#Preview {
    MainViewController()
}
