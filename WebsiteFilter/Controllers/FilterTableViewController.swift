//
//  FilterTableViewController.swift
//  WebsiteFilter
//
//  Created by a.drobot on 21.11.2024.
//

import UIKit

protocol FilterTableDelegate: AnyObject {
    func didUpdateRules(_ rules: [String])
}

class FilterTableViewController: UITableViewController {
    
    weak var delegate: FilterTableDelegate?
    
    private let filterTextField = UITextField()
    private let headerView = UIView()
    private let addFilterButton = UIButton()
    private var defaultsData: UserDefaults = UserDefaults.standard
    private var savedRules: [String] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupFilterHeader()
        
        if let rulesArray = defaultsData.object(forKey: "Rules") as? [String] {
            savedRules = rulesArray
        }
        
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        
    }
    
    @objc func addFilterButtonTapped() {
        guard let newRule = filterTextField.text, !newRule.isEmpty else { return }
        savedRules.append(newRule.lowercased())
        defaultsData.set(savedRules, forKey: "Rules")
        tableView.reloadData()
        filterTextField.text = ""
        
        delegate?.didUpdateRules(savedRules)
    }
    
    @objc func deleteRuleTapped(_ sender: UIButton) {
        savedRules.remove(at: sender.tag)
        defaultsData.set(savedRules, forKey: "Rules")
        tableView.reloadData()
    }
    
    override func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return savedRules.count
    }
    
    
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        
        for view in cell.contentView.subviews {
            view.removeFromSuperview()
        }
        
        cell.textLabel?.text = savedRules[indexPath.row]
        
        let deleteButton = UIButton(type: .system)
        deleteButton.addTarget(self, action: #selector(deleteRuleTapped(_:)), for: .touchUpInside)
        deleteButton.tag = indexPath.row
        
        deleteButton.translatesAutoresizingMaskIntoConstraints = false
        deleteButton.setImage(UIImage(systemName: "minus.circle.fill"), for: .normal)
        deleteButton.tintColor = .red
        
        cell.contentView.addSubview(deleteButton)
        
        NSLayoutConstraint.activate([
            deleteButton.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -16),
            deleteButton.centerYAnchor.constraint(equalTo: cell.contentView.centerYAnchor)
        ])
        
        return cell
    }
    
    private func setupFilterHeader() {
        filterTextField.placeholder = "Enter a rule"
        filterTextField.translatesAutoresizingMaskIntoConstraints = false
        filterTextField.borderStyle = .roundedRect
        filterTextField.autocorrectionType = .no
        filterTextField.keyboardAppearance = .default
        
        filterTextField.delegate = self
        
        headerView.addSubview(filterTextField)
        
        headerView.frame = CGRect(x: 0, y: 0, width: tableView.frame.width, height: 56)
        tableView.tableHeaderView = headerView
        
        addFilterButton.setTitle("Add", for: .normal)
        addFilterButton.backgroundColor = .systemBlue
        addFilterButton.translatesAutoresizingMaskIntoConstraints = false
        addFilterButton.addTarget(self, action: #selector(addFilterButtonTapped), for: .touchUpInside)
        addFilterButton.layer.cornerRadius = 8
        
        headerView.addSubview(addFilterButton)
        
        NSLayoutConstraint.activate([
            addFilterButton.rightAnchor.constraint(equalTo: headerView.rightAnchor, constant: -16),
            addFilterButton.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 16),
            addFilterButton.heightAnchor.constraint(equalToConstant: 40),
            addFilterButton.widthAnchor.constraint(equalToConstant: 40),
            
            filterTextField.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            filterTextField.trailingAnchor.constraint(equalTo: addFilterButton.leadingAnchor, constant: -16),
            filterTextField.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 16),
            filterTextField.bottomAnchor.constraint(equalTo: headerView.bottomAnchor),
        ])
    }
}

extension FilterTableViewController: UITextFieldDelegate {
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
        textField.resignFirstResponder()
        return true
    }
}

#Preview {
    FilterTableViewController()
}
