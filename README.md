# PostlyiOSUIKit

A social media iOS app built with UIKit as part of the Postly iOS coding challenge.

## Features

- **Login** — authenticate with username/password or continue as a guest
- **Post List** — browse all posts with user avatars, usernames, titles, and descriptions
- **User Information** — tap any avatar or username to view user details in a modal, with email domain validation

## How to Build and Run

1. Open `PostlyiOSUIKit.xcodeproj` in Xcode 16+
2. Select an iOS Simulator (iPhone 15 or later recommended)
3. Press `Cmd + R` to build and run

No third-party dependencies or package managers required.

## API Endpoint

This app talks to a small, zero-dependency clone of the challenge API. The base URL is hardcoded to `http://192.168.2.56:3005/`, which is a Node server running on the author's local network — **it is not reachable from other networks**, so the app will fail to load data when cloned elsewhere.

To run against your own backend, change the base URL in `PostlyiOSUIKit/Services/NetworkService.swift` (`baseUrlString`). Expected contract:

- `GET /login` — HTTP Basic Auth header (empty credentials = guest) → `{ "api_key": "..." }`
- `GET /posts` — header `x-access-token: <api_key>` → list of posts
- `GET /users` — header `x-access-token: <api_key>` → list of users (each with an `avatar` URL)

## Architecture

The project follows the **MVVM (Model-View-ViewModel)** pattern with **Combine** for reactive data binding.

```
Model          → Data structs (UserModel, PostModel, etc.)
ViewModel      → Business logic and state (@Published + Combine)
View           → UIKit ViewControllers (UI layout + binding)
```

### Key Design Decisions

- **Dependency Injection** — A `DependencyContainer` centralizes service creation and is passed through the view hierarchy, making dependencies explicit and testable
- **Protocol-Oriented Networking** — `NetworkServiceProtocol` and `ImageLoaderServiceProtocol` allow services to be swapped or mocked behind a stable interface
- **Singleton Services** — `NetworkService` and `ImageLoaderService` are singletons accessed only through the DI container, never directly in ViewControllers
- **Combine Bindings** — ViewModels expose `@Published` state enums that ViewControllers subscribe to via `sink`, enabling a unidirectional data flow
- **Async/Await** — All networking uses Swift concurrency for clean, readable asynchronous code

## Project Structure

```
PostlyiOSUIKit/
├── Root/
│   ├── AppDelegate.swift
│   ├── SceneDelegate.swift
│   └── DependencyContainer.swift
├── Models/
│   ├── UserModel.swift
│   ├── PostModel.swift
│   └── LoginResponse.swift
├── Services/
│   ├── NetworkService.swift
│   └── ImageLoaderService.swift
├── Screens/
│   ├── Login/
│   │   ├── LoginViewController.swift
│   │   └── LoginViewModel.swift
│   ├── PostList/
│   │   ├── PostListViewController.swift
│   │   ├── PostListViewModel.swift
│   │   └── PostCell.swift
│   └── UserInfo/
│       └── UserInfoViewController.swift
└── Utilities/
    └── EmailValidator.swift
```

## Assumptions

- The guest flow uses empty credentials, which the API accepts
- User avatars are loaded asynchronously with an in-memory cache to avoid redundant network calls
- Posts without a matching user are filtered out rather than displayed with missing data
- Email domain validation only checks the suffix (.com, .net, .biz) as specified, not full RFC 5322 compliance

## Future Improvements

- **Disk Caching** — persist avatar images to disk for offline support
- **Pagination** — load posts in pages rather than all at once for better performance with large datasets
- **Error Retry** — allow users to retry failed network requests directly from the error state
- **Search and Filter** — add the ability to search or filter posts by user or keyword
- **Unit Tests** — add a test target covering view models, the email validator, and the DI container
