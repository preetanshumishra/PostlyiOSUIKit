//
//  PostCell.swift
//  PostlyiOSUIKit
//
//  Created by Preetanshu Mishra on 2026-04-03.
//

import Foundation
import UIKit

final class PostCell: UITableViewCell {
    static let reuseIdentifier: String = "PostCell"
    
    var onUserTapped: (() -> Void)?
    private var imageTask: Task<Void, Never>?
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        
        setupUI()
        setupGestures()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private let avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 30
        imageView.backgroundColor = .systemGray5
        imageView.isUserInteractionEnabled = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let usernameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = .systemBlue
        label.isUserInteractionEnabled = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .bold)
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let bodyLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = .secondaryLabel
        label.numberOfLines = 3
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override func prepareForReuse() {
        super.prepareForReuse()
        
        imageTask?.cancel()
        imageTask = nil
        avatarImageView.image = nil
        usernameLabel.text = nil
        titleLabel.text = nil
        bodyLabel.text = nil
        onUserTapped = nil
    }
    
    private func setupUI() {
        selectionStyle = .none
        
        let stackView = UIStackView(arrangedSubviews: [usernameLabel, titleLabel, bodyLabel])
        stackView.axis = .vertical
        stackView.spacing = 4
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(avatarImageView)
        contentView.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            avatarImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            avatarImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            avatarImageView.widthAnchor.constraint(equalToConstant: 60),
            avatarImageView.heightAnchor.constraint(equalToConstant: 60),
            
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            stackView.leadingAnchor.constraint(equalTo: avatarImageView.trailingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }
        
    private func setupGestures() {
        let avatarTapGesture = UITapGestureRecognizer(target: self, action: #selector(userTapped))
        avatarImageView.addGestureRecognizer(avatarTapGesture)
        
        let usernameTapGesture = UITapGestureRecognizer(target: self, action: #selector(userTapped))
        usernameLabel.addGestureRecognizer(usernameTapGesture)
    }
    
    @objc func userTapped() {
        onUserTapped?()
    }
    
    func configure(with item: PostListViewModel.PostItem, imageLoaderService: ImageLoaderServiceProtocol) {
        usernameLabel.text = item.username
        titleLabel.text = item.title
        bodyLabel.text = item.body
        
        imageTask = Task {
            let image = await imageLoaderService.loadImage(from: item.avatarUrl)
            if !Task.isCancelled {
                avatarImageView.image = image ?? UIImage(systemName: "person.circle.fill")
            }
        }
    }
}
