# Contributing to Dental Emergency Trainer 🦷🤝

First of all, thank you for considering contributing to Dental Emergency Trainer! We welcome contributions from everyone, whether you're fixing bugs, improving documentation, or adding new features.

## 📋 Table of Contents

- [Code of Conduct](#-code-of-conduct)
- [How Can I Contribute?](#-how-can-i-contribute)
- [Getting Started](#-getting-started)
- [Development Workflow](#-development-workflow)
- [Coding Guidelines](#-coding-guidelines)
- [Commit Message Guidelines](#-commit-message-guidelines)
- [Pull Request Process](#-pull-request-process)
- [Issue Reporting](#-issue-reporting)
- [Feature Requests](#-feature-requests)
- [Community](#-community)

## 🤝 Code of Conduct

By participating in this project, you agree to abide by our [Code of Conduct](CODE_OF_CONDUCT.md). Please read it to understand the expected behavior.

## 🙋 How Can I Contribute?

There are many ways to contribute to Dental Emergency Trainer:

### 🐛 Bug Reports
- Report bugs by opening issues
- Include detailed steps to reproduce
- Provide screenshots if possible
- Specify device, iOS version, and Xcode version

### 📝 Documentation
- Improve existing documentation
- Add missing documentation
- Update outdated information
- Translate documentation to other languages

### 💻 Code Contributions
- Fix existing bugs
- Implement new features
- Improve performance
- Add unit tests
- Refactor code for better maintainability

### 🌍 Localization
- Add support for new languages
- Improve existing translations
- Fix translation issues

### 🎨 Design
- Improve UI/UX
- Create better icons and graphics
- Suggest design improvements

## 🚀 Getting Started

1. **Fork the repository** on GitHub
2. **Clone your fork**:
   ```bash
   git clone https://github.com/your-username/DentalEmergencyTrainer.git
   cd DentalEmergencyTrainer
   ```
3. **Set up the project**:
   - Open in Xcode 15.0+
   - Set up your development team
   - Add your API keys (see README.md)
4. **Create a branch**:
   ```bash
   git checkout -b feature/your-feature-name
   ```

## 🔄 Development Workflow

### Branch Naming Convention

```
feature/your-feature-name      # New features
bugfix/issue-description       # Bug fixes
docs/documentation-topic       # Documentation improvements
refactor/code-area             # Code refactoring
test/test-description          # Testing improvements
```

### Workflow Steps

1. **Create a branch** for your work
2. **Make small, focused commits**
3. **Write tests** for your changes
4. **Update documentation** if needed
5. **Test thoroughly** on different devices
6. **Push to your fork**:
   ```bash
   git push origin feature/your-feature-name
   ```
7. **Open a Pull Request**

## 📏 Coding Guidelines

### Swift Style Guide

We follow the [Swift API Design Guidelines](https://swift.org/documentation/api-design-guidelines/) with some additional conventions:

```swift
// ✅ DO:
let maxScore = 4
var currentScore: Int
func calculateScore() -> Int

// ❌ DON'T:
let MaxScore = 4
var CurrentScore: Int
func CalculateScore() -> Int
```

### Code Organization

- **Keep files focused** - one class/struct per file
- **Use extensions** for protocol conformance and related functionality
- **Group related files** in appropriate directories
- **Keep methods short** - aim for < 30 lines per method

### Error Handling

```swift
// ✅ DO:
enum NetworkError: Error, LocalizedError {
    case invalidURL
    case networkError(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .networkError(let error): return "Network error: \(error.localizedDescription)"
        }
    }
}

// ❌ DON'T:
// Generic error handling without specific cases
```

### Comments

```swift
// ✅ DO:
/// Calculates the evaluation score based on completed criteria
/// - Returns: Score from 0 to 4
func calculateScore() -> Int {
    // Implementation
}

// ❌ DON'T:
// func calculateScore() -> Int { // calculates score }
```

## 📝 Commit Message Guidelines

We follow the [Conventional Commits](https://www.conventionalcommits.org/) specification:

```
<type>(<scope>): <description>

[optional body]

[optional footer]
```

### Commit Types

- `feat`: A new feature
- `fix`: A bug fix
- `docs`: Documentation only changes
- `style`: Changes that do not affect the meaning of the code (white-space, formatting, missing semi-colons, etc)
- `refactor`: A code change that neither fixes a bug nor adds a feature
- `perf`: A code change that improves performance
- `test`: Adding missing tests or correcting existing tests
- `chore`: Changes to the build process or auxiliary tools and libraries

### Examples

```bash
# Good examples
feat(auth): add OAuth2 login support
fix(evaluation): correct score calculation bug
docs(readme): update installation instructions
refactor(api): improve error handling in network layer
perf(audio): optimize audio playback performance
test(evaluation): add unit tests for parsing logic

# Bad examples (too vague)
fix: bug fixes
update: some changes
wip: work in progress
```

## 🔀 Pull Request Process

1. **Ensure your branch is up to date** with main:
   ```bash
   git fetch origin
   git rebase origin/main
   ```

2. **Push your changes** to your fork:
   ```bash
   git push origin feature/your-feature-name
   ```

3. **Open a Pull Request** on GitHub:
   - Use a clear, descriptive title
   - Include a detailed description of changes
   - Reference any related issues
   - Add screenshots if UI changes

4. **Wait for review**:
   - Be responsive to feedback
   - Make requested changes
   - Update the PR description if needed

5. **After approval**:
   - A maintainer will merge your PR
   - Your contribution will be part of the next release

## 🐛 Issue Reporting

When reporting issues, please include:

1. **Detailed description** of the problem
2. **Steps to reproduce** the issue
3. **Expected behavior** vs **actual behavior**
4. **Screenshots or videos** if applicable
5. **Environment details**:
   - Device model
   - iOS version
   - Xcode version
   - Any relevant API keys (redact sensitive info)

### Issue Template

```markdown
## Description

Clear and concise description of what the bug is.

## Steps to Reproduce

1. Go to '...'
2. Click on '....'
3. Scroll down to '....'
4. See error

## Expected Behavior

What you expected to happen.

## Actual Behavior

What actually happened.

## Screenshots

If applicable, add screenshots to help explain your problem.

## Environment

- Device: [e.g. iPhone 14 Pro]
- iOS Version: [e.g. 17.2]
- Xcode Version: [e.g. 15.1]
- Additional context: [e.g. API keys configured, specific language selected]

## Possible Solution

If you have suggestions for a fix, please describe them.
```

## 💡 Feature Requests

For feature requests, please include:

1. **Detailed description** of the proposed feature
2. **Use cases** and benefits
3. **Mockups or wireframes** if UI changes
4. **Technical considerations** if applicable

### Feature Request Template

```markdown
## Feature Request

Is your feature request related to a problem? Please describe.

## Proposed Solution

A clear and concise description of what you want to happen.

## Alternatives Considered

Any alternative solutions or features you've considered.

## Additional Context

Add any other context or screenshots about the feature request here.
```

## 🤝 Community

### Ways to Get Involved

- **Answer questions** on GitHub issues
- **Review pull requests** from other contributors
- **Help with documentation** and translations
- **Share your experience** using the app
- **Promote the project** to others who might benefit

### Communication

- **GitHub Issues**: For bug reports and feature requests
- **Pull Requests**: For code contributions
- **Discussions**: For general questions and ideas

## 🎓 Learning Resources

If you're new to iOS development or want to learn more:

- [Apple Developer Documentation](https://developer.apple.com/documentation/)
- [Swift Programming Language](https://docs.swift.org/swift-book/)
- [Ray Wenderlich Tutorials](https://www.raywenderlich.com/)
- [SwiftUI Tutorials](https://developer.apple.com/tutorials/swiftui)

## 🙏 Thank You!

Your contributions help make Dental Emergency Trainer better for everyone. Whether it's fixing a typo, reporting a bug, or implementing a major feature, every contribution is valuable and appreciated!

Happy coding! 🚀