//
//  LoginViewModel.swift
//  PostlyiOSUIKit
//
//  Created by Preetanshu Mishra on 2026-04-03.
//

import Foundation

enum LoginValidationError: LocalizedError {
    case emptyCredentials
    case emptyUsername
    case emptyPassword
    
    var errorDescription: String? {
        switch self {
        case .emptyCredentials:
            return "Please enter a username and password."
        case .emptyUsername:
            return "Please enter a username."
        case .emptyPassword:
            return "Please enter a password."
        }
    }
}

final class LoginViewModel {
    
    private let networkService: NetworkServiceProtocol
    init (networkService: NetworkServiceProtocol) {
        self.networkService = networkService
    }
    
    enum State {
        case idle
        case loading
        case success(token: String, isGuest: Bool)
        case failure(Error)
    }
    
    @Published private(set) var state: State = .idle
    
    func login(username: String, password: String) async {
        let trimmedUsername = username.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !(trimmedUsername.isEmpty && trimmedPassword.isEmpty) else {
            state = .failure(LoginValidationError.emptyCredentials)
            return
        }
        
        guard !trimmedUsername.isEmpty else {
            state = .failure(LoginValidationError.emptyUsername)
            return
        }
        
        guard !trimmedPassword.isEmpty else {
            state = .failure(LoginValidationError.emptyPassword)
            return
        }
        
        state = .loading
        do {
            let token = try await networkService.fetchUserToken(username: trimmedUsername, password: trimmedPassword)
            state = .success(token: token, isGuest: false)
        } catch {
            state = .failure(error)
        }
    }
    
    func continueAsGuest() async {
        state = .loading
        do {
            let token = try await networkService.fetchUserToken(username: "", password: "")
            state = .success(token: token, isGuest: true)
        } catch {
            state = .failure(error)
        }
    }
}
