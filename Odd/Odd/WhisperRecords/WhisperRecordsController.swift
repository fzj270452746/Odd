//
//  WhisperRecordsController.swift
//  Odd
//
//  Created by Zhao on 2025/10/30.
//

import UIKit

class WhisperRecordsController: UIViewController {
    
    // MARK: - Properties
    var verdantRecords: [VerdantRecord] = []
    
    // MARK: - UI Components
    let backdropImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "oddback")
        imageView.contentMode = .scaleAspectFill
        return imageView
    }()
    
    let overlayDimmer: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        return view
    }()
    
    let navigationBarView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.3)
        return view
    }()
    
    let retreatButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "arrow.left.circle.fill"), for: .normal)
        button.tintColor = .white
        button.transform = CGAffineTransform(scaleX: 1.5, y: 1.5)
        return button
    }()
    
    let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Records"
        label.font = UIFont.boldSystemFont(ofSize: 28)
        label.textColor = VerdantTheme.accentGold
        label.textAlignment = .center
        return label
    }()
    
    let obliterateAllButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Clear All", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = VerdantTheme.secondaryTint.withAlphaComponent(0.8)
        button.layer.cornerRadius = 8
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 14)
        return button
    }()
    
    let tableView: UITableView = {
        let table = UITableView(frame: .zero, style: .plain)
        table.backgroundColor = .clear
        table.separatorStyle = .none
        return table
    }()
    
    let emptyStateLabel: UILabel = {
        let label = UILabel()
        label.text = "No game records yet.\nStart playing to create your first record!"
        label.font = UIFont.systemFont(ofSize: 18)
        label.textColor = VerdantTheme.neutralLight
        label.textAlignment = .center
        label.numberOfLines = 0
        label.isHidden = true
        return label
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        assembleInterface()
        configureActions()
        loadRecords()
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        backdropImageView.frame = view.bounds
        overlayDimmer.frame = view.bounds
    }
    
    // MARK: - Setup
    func assembleInterface() {
        view.addSubview(backdropImageView)
        view.addSubview(overlayDimmer)
        view.addSubview(navigationBarView)
        
        navigationBarView.addSubview(retreatButton)
        navigationBarView.addSubview(titleLabel)
        navigationBarView.addSubview(obliterateAllButton)
        
        view.addSubview(tableView)
        view.addSubview(emptyStateLabel)
        
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(RecordCellView.self, forCellReuseIdentifier: "RecordCell")
        
        configureConstraints()
    }
    
    func configureConstraints() {
        navigationBarView.translatesAutoresizingMaskIntoConstraints = false
        retreatButton.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        obliterateAllButton.translatesAutoresizingMaskIntoConstraints = false
        tableView.translatesAutoresizingMaskIntoConstraints = false
        emptyStateLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            navigationBarView.topAnchor.constraint(equalTo: view.topAnchor),
            navigationBarView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            navigationBarView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            navigationBarView.heightAnchor.constraint(equalToConstant: 100),
            
            retreatButton.leadingAnchor.constraint(equalTo: navigationBarView.leadingAnchor, constant: 20),
            retreatButton.bottomAnchor.constraint(equalTo: navigationBarView.bottomAnchor, constant: -10),
            retreatButton.widthAnchor.constraint(equalToConstant: 40),
            retreatButton.heightAnchor.constraint(equalToConstant: 40),
            
            titleLabel.centerXAnchor.constraint(equalTo: navigationBarView.centerXAnchor),
            titleLabel.bottomAnchor.constraint(equalTo: navigationBarView.bottomAnchor, constant: -10),
            
            obliterateAllButton.trailingAnchor.constraint(equalTo: navigationBarView.trailingAnchor, constant: -20),
            obliterateAllButton.bottomAnchor.constraint(equalTo: navigationBarView.bottomAnchor, constant: -10),
            obliterateAllButton.widthAnchor.constraint(equalToConstant: 100),
            obliterateAllButton.heightAnchor.constraint(equalToConstant: 36),
            
            tableView.topAnchor.constraint(equalTo: navigationBarView.bottomAnchor, constant: 20),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            emptyStateLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyStateLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            emptyStateLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
        ])
    }
    
    func configureActions() {
        retreatButton.addTarget(self, action: #selector(retreatAction), for: .touchUpInside)
        obliterateAllButton.addTarget(self, action: #selector(obliterateAllAction), for: .touchUpInside)
    }
    
    // MARK: - Data
    func loadRecords() {
        verdantRecords = VerdantStorageManager.shared.retrieveAllRecords()
        emptyStateLabel.isHidden = !verdantRecords.isEmpty
        tableView.reloadData()
    }
    
    // MARK: - Actions
    @objc func retreatAction() {
        dismiss(animated: true)
    }
    
    @objc func obliterateAllAction() {
        let alert = UIAlertController(
            title: "Clear All Records?",
            message: "This action cannot be undone.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Clear", style: .destructive) { _ in
            VerdantStorageManager.shared.obliterateAllRecords()
            self.loadRecords()
        })
        
        present(alert, animated: true)
    }
}

// MARK: - TableView Delegate & DataSource
extension WhisperRecordsController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return verdantRecords.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "RecordCell", for: indexPath) as! RecordCellView
        let record = verdantRecords[indexPath.row]
        cell.configureWithRecord(record)
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UIDevice.current.userInterfaceIdiom == .pad ? 120 : 100
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let record = verdantRecords[indexPath.row]
            VerdantStorageManager.shared.obliterateRecord(identifier: record.recordIdentifier)
            loadRecords()
        }
    }
}

// MARK: - Custom Cell
class RecordCellView: UITableViewCell {
    
    let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.39)
        view.layer.cornerRadius = 12
        return view
    }()
    
    let modeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.boldSystemFont(ofSize: 18)
        label.textColor = VerdantTheme.accentGold
        return label
    }()
    
    let scoreLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16)
        label.textColor = .white
        return label
    }()
    
    let durationLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16)
        label.textColor = .white
        return label
    }()
    
    let dateLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = VerdantTheme.neutralLight.withAlphaComponent(0.8)
        return label
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        selectionStyle = .none
        
        contentView.addSubview(containerView)
        containerView.addSubview(modeLabel)
        containerView.addSubview(scoreLabel)
        containerView.addSubview(durationLabel)
        containerView.addSubview(dateLabel)
        
        configureConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configureConstraints() {
        containerView.translatesAutoresizingMaskIntoConstraints = false
        modeLabel.translatesAutoresizingMaskIntoConstraints = false
        scoreLabel.translatesAutoresizingMaskIntoConstraints = false
        durationLabel.translatesAutoresizingMaskIntoConstraints = false
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            
            modeLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            modeLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            
            scoreLabel.topAnchor.constraint(equalTo: modeLabel.bottomAnchor, constant: 6),
            scoreLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            
            durationLabel.topAnchor.constraint(equalTo: scoreLabel.topAnchor),
            durationLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            
            dateLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -10),
            dateLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
        ])
    }
    
    func configureWithRecord(_ record: VerdantRecord) {
        let mode = record.challengeMode == 1 ? ChallengeMode.solitaire : ChallengeMode.ensemble
        modeLabel.text = mode.description
        scoreLabel.text = "Score: \(record.accuracyScore)/\(record.tilesAnswered)"
        durationLabel.text = "Time: \(record.formattedDuration)"
        dateLabel.text = record.formattedDate
    }
}

