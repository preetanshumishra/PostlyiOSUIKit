//
//  PostListViewModel.swift
//  PostlyiOSUIKit
//
//  Created by Preetanshu Mishra on 2026-04-03.
//

import Foundation

final class PostListViewModel {
    
    struct PostItem {
        let postId: Int
        let userId: Int
        let title: String
        let body: String
        let username: String
        let avatarUrl: String
        let userEmail: String
    }
    
    enum State {
        case loading
        case loaded([PostItem])
        case error(Error)
    }
    
    @Published private(set) var state: State = .loading
    
    let isGuest: Bool
    private let networkService: NetworkServiceProtocol
    private let token: String
    
    init(networkService: NetworkServiceProtocol, token: String, isGuest: Bool) {
        self.networkService = networkService
        self.token = token
        self.isGuest = isGuest
    }
    
    func loadPosts() async {
        do {
            async let usersResult = networkService.fetchUsers(token: token)
            async let postsResult = networkService.fetchPosts(token: token)
            
            let (users, posts) = try await (usersResult, postsResult)
            
            let userMap = Dictionary(uniqueKeysWithValues: users.map { ($0.id, $0) })
            
            let displayItems = posts.compactMap { post -> PostItem? in
                guard let user = userMap[post.userId] else { return nil }
                
                return PostItem(postId: post.id,
                                userId: post.userId,
                                title: post.title,
                                body: post.body,
                                username: user.username,
                                avatarUrl: user.avatar,
                                userEmail: user.email)
            }
            
            state = .loaded(displayItems)
        } catch {
            state = .error(error)
        }
    }
}
