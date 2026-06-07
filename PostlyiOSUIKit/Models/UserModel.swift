//
//  UserModel.swift
//  PostlyiOSUIKit
//
//  Created by Preetanshu Mishra on 2026-04-03.
//

import Foundation

struct UserModel: Codable, Equatable {
    let id: Int
    let avatar: String
    let name: String
    let email: String
    let username: String
}
