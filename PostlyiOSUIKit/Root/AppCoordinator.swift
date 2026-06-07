//
//  AppCoordinator.swift
//  PostlyiOSUIKit
//
//  Created by Preetanshu Mishra on 2026-04-12.
//

import Foundation
import UIKit

protocol AppCoordinatorProtocol: AnyObject {
    func start()
}

final class AppCoordinator: AppCoordinatorProtocol {
    private let navigationController: UINavigationController
    private let container: DependencyContainerProtocol
    
    init(navigationController: UINavigationController, container: DependencyContainerProtocol) {
        self.navigationController = navigationController
        self.container = container
    }
    
    func start() {
        let loginViewController = container.makeLoginViewController { [weak self] token, isGuest in
            self?.showPostList(token: token, isGuest: isGuest)
        }
        navigationController.setViewControllers([loginViewController], animated: false)
    }
    
    private func showPostList(token: String, isGuest: Bool) {
        let postListViewController = container.makePostListViewController(
            token: token,
            isGuest: isGuest) { [weak self] in
            self?.navigationController.popToRootViewController(animated: true)
        }
        navigationController.pushViewController(postListViewController, animated: true)
    }
}
