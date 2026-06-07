//
//  UserInfoViewController.swift
//  PostlyiOSUIKit
//
//  Created by Preetanshu Mishra on 2026-04-04.
//

import Foundation
import UIKit

final class UserInfoViewController: UIViewController {
    
    private let username: String
    private let avatarUrl: String
    private let email: String
    
    private let imageLoaderService: ImageLoaderServiceProtocol
    
    init(username: String, avatarUrl: String, email: String, imageLoaderService: ImageLoaderServiceProtocol) {
        self.username = username
        self.avatarUrl = avatarUrl
        self.email = email
        self.imageLoaderService = imageLoaderService
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private let avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.backgroundColor = .systemGray5
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let usernameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 20, weight: .semibold)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let emailLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .regular)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let warningImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "exclamationmark.triangle.fill")
        imageView.tintColor = .systemYellow
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        configure()
    }
    
    private func setupUI() {
        let emailStackView = UIStackView(arrangedSubviews: [emailLabel, warningImageView])
        emailStackView.axis = .horizontal
        emailStackView.spacing = 8
        emailStackView.translatesAutoresizingMaskIntoConstraints = false
        
        let stackView = UIStackView(arrangedSubviews: [avatarImageView, usernameLabel, emailStackView])
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stackView.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 32),
            stackView.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -32),
            
            avatarImageView.widthAnchor.constraint(equalToConstant: 100),
            avatarImageView.heightAnchor.constraint(equalToConstant: 100),
            
            warningImageView.widthAnchor.constraint(equalToConstant: 20),
            warningImageView.heightAnchor.constraint(equalToConstant: 20)
        ])
    }
    
    private func configure() {
        usernameLabel.text = username
        emailLabel.text = email
        warningImageView.isHidden = EmailValidator.isValidDomain(email: email)
        
        Task {
            let image = await imageLoaderService.loadImage(from: avatarUrl)
            avatarImageView.image = image ?? UIImage(systemName: "person.circle.fill")
        }
    }
}
