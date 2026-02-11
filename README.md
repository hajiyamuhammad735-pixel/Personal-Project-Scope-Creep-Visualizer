# Personal Project Scope Creep Visualizer

A blockchain-based system for tracking and visualizing the natural expansion of personal software projects from simple MVPs to over-engineered distributed systems.

## Overview

The Personal Project Scope Creep Visualizer is a Clarity smart contract system built on the Stacks blockchain that helps developers document, track, and visualize the inevitable scope creep that occurs in personal projects. What starts as "a simple todo app" often evolves into "a distributed real-time collaborative platform with blockchain integration."

This project provides two core smart contracts:

1. **MVP Feature List Inflation Rate Contract** - Tracks how minimum viable products grow exponentially before implementation
2. **Technology Stack Overengineering Index Contract** - Monitors the accumulation of buzzwords and technologies in project stacks

## Problem Statement

Every developer has experienced the phenomenon where a weekend project gradually accumulates features, technologies, and complexity until it becomes unmaintainable. This system aims to:

- Quantify scope creep in measurable units
- Track feature inflation over time
- Monitor technology stack complexity
- Provide transparency through blockchain immutability
- Create accountability for project planning

## Features

### MVP Feature List Inflation Rate Contract

- **Feature Registration**: Record initial MVP feature sets with timestamps
- **Inflation Tracking**: Monitor how feature counts grow over time
- **Growth Rate Calculation**: Calculate percentage increases in scope
- **Historical Records**: Immutable record of all feature additions
- **Project Analytics**: Query inflation rates and feature growth patterns

### Technology Stack Overengineering Index Contract

- **Stack Registration**: Document initial technology choices
- **Technology Addition**: Track each new buzzword/technology added
- **Complexity Scoring**: Calculate overengineering index based on stack size
- **Trend Analysis**: Monitor technology adoption patterns
- **Buzzword Detection**: Flag common overengineering indicators (GraphQL, Redis, Kafka, ML, edge computing, blockchain, microservices)

## Smart Contract Architecture

### Data Structures

- **Project Records**: Store project metadata, creator info, and timestamps
- **Feature Lists**: Track features with versions and addition dates
- **Technology Stacks**: Maintain lists of technologies with complexity weights
- **Metrics**: Calculate and store inflation rates and overengineering indices

### Core Functions

- Project initialization and registration
- Feature addition and version tracking
- Technology stack updates
- Metric calculations and queries
- Historical data retrieval

## Use Cases

1. **Personal Accountability**: Track your own project scope to stay focused
2. **Team Transparency**: Share project evolution with stakeholders
3. **Learning Tool**: Analyze patterns in project growth for future planning
4. **Portfolio Documentation**: Demonstrate project evolution to employers
5. **Research Data**: Aggregate data on software project scope creep patterns

## Technical Stack

- **Blockchain**: Stacks Blockchain
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet testing framework with Vitest

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/hajiyamuhammad735-pixel/Personal-Project-Scope-Creep-Visualizer.git

# Navigate to project directory
cd Personal-Project-Scope-Creep-Visualizer

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Contract Deployment

```bash
# Deploy to Devnet
clarinet integrate

# Deploy to Testnet
clarinet deploy --testnet

# Deploy to Mainnet
clarinet deploy --mainnet
```

## Contract Interactions

### Register a Project

```clarity
(contract-call? .mvp-feature-list-inflation-rate register-project 
    "My Todo App" 
    "A simple todo application" 
    u3)
```

### Add a Feature

```clarity
(contract-call? .mvp-feature-list-inflation-rate add-feature 
    u1 
    "Real-time collaboration")
```

### Track Technology Addition

```clarity
(contract-call? .technology-stack-overengineering-index add-technology 
    u1 
    "Kafka" 
    u5)
```

### Query Metrics

```clarity
(contract-call? .mvp-feature-list-inflation-rate get-inflation-rate u1)
(contract-call? .technology-stack-overengineering-index get-overengineering-index u1)
```

## Project Structure

```
Personal-Project-Scope-Creep-Visualizer/
├── contracts/
│   ├── mvp-feature-list-inflation-rate.clar
│   └── technology-stack-overengineering-index.clar
├── tests/
│   ├── mvp-feature-list-inflation-rate.test.ts
│   └── technology-stack-overengineering-index.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
├── README.md
└── .gitignore
```

## Development Roadmap

- [x] Core contract implementation
- [x] Basic feature tracking
- [x] Technology stack monitoring
- [ ] Web-based UI for visualization
- [ ] Analytics dashboard
- [ ] Historical data export
- [ ] Integration with GitHub API
- [ ] Machine learning predictions for scope creep
- [ ] Mobile application
- [ ] Multi-chain support

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues.

## License

MIT License - See LICENSE file for details

## Acknowledgments

Built with Clarinet and Clarity for the Stacks blockchain ecosystem.

## Contact

GitHub: [@hajiyamuhammad735-pixel](https://github.com/hajiyamuhammad735-pixel)

---

*Note: This project is a humorous take on software development patterns but implements real, functional smart contracts for tracking project metrics.*
