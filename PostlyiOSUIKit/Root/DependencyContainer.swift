//
//  DependencyContainer.swift
//  PostlyiOSUIKit
//
//  Created by Preetanshu Mishra on 2026-04-04.
//

import Foundation

protocol DependencyContainerProtocol {
    
    func makeLoginViewController(onAuthenticated: @escaping (String, Bool) -> Void) -> LoginViewController
    func makePostListViewController(token: String, isGuest: Bool, onFinish: @escaping () -> Void) -> PostListViewController
}

final class DependencyContainer: DependencyContainerProtocol {
    
    let networkService: NetworkServiceProtocol
    let imageLoaderService: ImageLoaderServiceProtocol
    
    init(networkService: NetworkServiceProtocol,
         imageLoaderService: ImageLoaderServiceProtocol) {
        self.networkService = networkService
        self.imageLoaderService = imageLoaderService
    }
    
    // MARK: - View Model Factories

    func makeLoginViewModel() -> LoginViewModel {
        LoginViewModel(networkService: networkService)
    }

    func makePostListViewModel(token: String, isGuest: Bool) -> PostListViewModel {
        PostListViewModel(networkService: networkService, token: token, isGuest: isGuest)
    }
    
    // MARK: - View Controller Factories & DependencyContainerProtocol
    
    func makeLoginViewController(onAuthenticated: @escaping (_ token: String, _ isGuest: Bool) -> Void) -> LoginViewController {
        let viewModel = makeLoginViewModel()
        return LoginViewController(viewModel: viewModel, onAuthenticated: onAuthenticated)
    }
    
    func makePostListViewController(token: String, isGuest: Bool, onFinish: @escaping () -> Void) -> PostListViewController {
        let viewModel = makePostListViewModel(token: token, isGuest: isGuest)
        return PostListViewController(viewModel: viewModel, imageLoaderService: imageLoaderService, onFinish: onFinish)
    }
}
