//
//  PostListViewController.swift
//  PostlyiOSUIKit
//
//  Created by Preetanshu Mishra on 2026-04-03.
//

import Foundation
import UIKit
import Combine

final class PostListViewController: UIViewController {
    
    private let viewModel: PostListViewModel
    private let imageLoaderService: ImageLoaderServiceProtocol
    private let onFinish: () -> Void
    private var cancellables = Set<AnyCancellable>()
    private var displayItems: [PostListViewModel.PostItem] = []
    
    init(viewModel: PostListViewModel,
         imageLoaderService: ImageLoaderServiceProtocol,
         onFinish: @escaping () -> Void) {
        self.viewModel = viewModel
        self.imageLoaderService = imageLoaderService
        self.onFinish = onFinish
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private let tableView: UITableView = {
        let tableView = UITableView()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        return tableView
    }()
    
    private let activityIndicator: UIActivityIndicatorView = {
        let activityIndicator = UIActivityIndicatorView(style: .large)
        activityIndicator.hidesWhenStopped = true
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        return activityIndicator
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Posts"
        setupNavBar()
        setupUI()
        bindViewModel()
        Task { await viewModel.loadPosts() }
    }
    
    private func setupNavBar() {
        navigationItem.hidesBackButton = true
        navigationController?.setNavigationBarHidden(false, animated: false)
        
        if viewModel.isGuest {
            let exitItem = UIBarButtonItem(title: "Exit", style: .plain, target: self, action: #selector(exitTapped))
            navigationItem.rightBarButtonItem = exitItem
        } else {
            let logoutItem = UIBarButtonItem(title: "Logout", style: .plain, target: self, action: #selector(logoutTapped))
            navigationItem.rightBarButtonItem = logoutItem
        }
    }
    
    private func setupUI() {
        tableView.dataSource = self
        tableView.register(PostCell.self, forCellReuseIdentifier: PostCell.reuseIdentifier)
        
        view.addSubview(tableView)
        view.addSubview(activityIndicator)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func bindViewModel() {
        viewModel.$state
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self else { return }
                switch state {
                case .loading:
                    self.activityIndicator.startAnimating()
                    self.tableView.isHidden = true
                case .loaded(let items):
                    self.activityIndicator.stopAnimating()
                    self.tableView.isHidden = false
                    self.displayItems = items
                    self.tableView.reloadData()
                case .error(let error):
                    self.activityIndicator.stopAnimating()
                    self.showError(error: error)
                }
            }
            .store(in: &cancellables)
    }
    
    @objc private func exitTapped() {
        let alert = UIAlertController(title: nil, message: "Thank you for trialing this app", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: { [weak self] _ in
            self?.onFinish()
        }))
        present(alert, animated: true)
    }
    
    @objc private func logoutTapped() {
        onFinish()
    }
    
    private func showError(error: Error) {
        let alert = UIAlertController(title: "Error", message: error.localizedDescription, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

extension PostListViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        displayItems.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: PostCell.reuseIdentifier, for: indexPath) as? PostCell else {
            return UITableViewCell()
        }
        
        let item = displayItems[indexPath.row]
        cell.configure(with: item, imageLoaderService: imageLoaderService)
        cell.onUserTapped = { [weak self] in
            guard let self else { return }
            let userInfoViewController = UserInfoViewController(
                username: item.username,
                avatarUrl: item.avatarUrl,
                email: item.userEmail,
                imageLoaderService: self.imageLoaderService
            )
            self.present(userInfoViewController, animated: true)
        }
        return cell
    }
}
