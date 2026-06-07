//
//  PostModel.swift
//  PostlyiOSUIKit
//
//  Created by Preetanshu Mishra on 2026-04-03.
//

import Foundation

struct PostModel: Codable, Equatable {
    let userId: Int
    let id: Int
    let title: String
    let body: String
}
