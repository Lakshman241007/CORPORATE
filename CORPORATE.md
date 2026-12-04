# CORPORATE — Master Project Reference

**Version:** 1.0 Early Access  
**Platform:** Roblox  
**Project Type:** Corporate Management Simulation  
**Document Role:** Central Game Overview, Architecture Reference & Development Roadmap

---

# 1. Project Overview

CORPORATE is a business management simulation where players establish, develop, and manage their own corporations while competing against independently operating NPC corporations within a shared corporate ecosystem.

Players begin with limited capital and a small office. Through strategic management, recruitment, product development, financial planning, research, and expansion, they gradually build powerful corporations.

The game features two types of competing businesses:

- **Player Corporations:** Companies controlled and managed by real players.
- **NPC Corporations:** Independently operating AI-controlled companies that make their own business decisions.

Both operate using the same fundamental economic rules.

# 2. Core Game Vision

The objective is to create a living corporate ecosystem rather than a conventional upgrade-based tycoon.

Every corporation should have the ability to:

- Establish and operate a business.
- Recruit and manage employees.
- Generate revenue and pay expenses.
- Develop products and services.
- Invest in research.
- Expand operations.
- Improve company valuation.
- Compete for market opportunities.
- Rise or fall in corporate rankings.

**Core Identity:**

Build your corporation while competing against an entire ecosystem of independently operating businesses.

# 3. Core Design Pillars

1. Strategic Business Management.
2. Living Corporate Simulation.
3. Autonomous NPC Competition.
4. Shared Economic Rules.
5. Meaningful Company Progression.
6. Competitive Fairness.
7. Persistent Corporate Development.
8. Expandable Technical Architecture.

# 4. Industries

Early Access includes three starting industries.

## 4.1 Technology

Focus: Software, applications, digital platforms, research and innovation.

## 4.2 Marketing

Focus: Advertising campaigns, branding, customer acquisition and marketing services.

## 4.3 Manufacturing

Focus: Physical goods, production operations, equipment, inventory and sales.

Each industry has different operational mechanics but uses shared company, employee, finance and progression systems.

# 5. Core Gameplay Systems

| System | Description |
|---|---|
| Company Creation | Establish company identity and choose an industry |
| Economy | Manage capital, revenue, expenses and profit |
| Employees | Recruit, train, promote and assign employees |
| Departments | HR, Finance, IT & Development, Marketing and Sales |
| Managers | Management and operational automation |
| Products | Develop products, services and projects |
| Research | Unlock improvements and capabilities |
| Headquarters | Construct and upgrade company offices |
| Progression | Company XP, levels and unlocks |
| Missions | Objectives and achievements |
| Events | Market opportunities and operational challenges |
| Persistence | Save, load and offline progression |
| Competition | Company rankings and leaderboards |

# 6. Corporate Ecosystem

The corporate ecosystem is one of the defining features of CORPORATE.

## Player Corporations

Players control their own companies and make strategic business decisions.

## NPC Corporations

NPC corporations operate independently through management and decision-making systems.

Their responsibilities include:

- Business management.
- Employee recruitment.
- Financial management.
- Department allocation.
- Product development.
- Research investment.
- Office expansion.
- Market competition.
- Corporate growth and financial difficulties.

## Shared Business Engine

Player and NPC corporations must follow the same fundamental business rules.

Their decision-making systems may differ, but their financial constraints, hiring rules, operating costs and business calculations must remain consistent.

## Corporate Competition

The ecosystem supports:

- Company valuation rankings.
- Revenue rankings.
- Profitability rankings.
- Growth rankings.
- Research and innovation rankings.
- Industry-specific rankings.
- Player-versus-NPC competition.
- Player-versus-player competition.

# 7. Economy

The economy is the foundation of the simulation.

Every corporation tracks:

- Cash.
- Revenue.
- Operating expenses.
- Employee salaries.
- Development costs.
- Research expenses.
- Net profit.
- Company valuation.
- Financial stability.

The economy must be server-authoritative, configurable, testable and shared between player and NPC businesses.

# 8. Technical Architecture

## Development Stack

| Technology | Responsibility |
|---|---|
| Roblox Studio | Game development and testing |
| Luau | Gameplay programming |
| Antigravity | AI-assisted development |
| Rojo | Source synchronization |
| Git | Version control |
| GitHub | Repository and collaboration |

## Architectural Principles

- Modular service architecture.
- Client-server separation.
- Server-authoritative gameplay.
- Shared business logic.
- Independent NPC decision-making.
- Centralized simulation clock.
- Controlled simulation scheduling.
- Versioned persistence.
- Configurable economic rules.
- Performance-conscious simulation.

# 9. Repository Architecture

The following is the planned Version 1.0 project structure. Paths represent the intended architecture and do not imply that every file already exists.

## Root

    CORPORATE/
    ├── README.md
    ├── CORPORATE.md
    ├── default.project.json
    ├── aftman.toml
    ├── selene.toml
    ├── stylua.toml
    │
    ├── docs/
    │   ├── 00_GAME_OVERVIEW/
    │   ├── 01_GAME_DESIGN/
    │   ├── 02_CORPORATE_ECOSYSTEM/
    │   ├── 03_ECONOMY_AND_BALANCE/
    │   ├── 04_TECHNICAL_ARCHITECTURE/
    │   ├── 05_DATA_AND_PERSISTENCE/
    │   ├── 06_UI_UX_AND_VISUALS/
    │   ├── 07_SECURITY_AND_QUALITY/
    │   ├── 08_DEVELOPMENT_ROADMAP/
    │   ├── 09_DECISIONS_AND_HISTORY/
    │   └── diagrams/
    │
    ├── src/
    │   ├── ReplicatedStorage/
    │   │   ├── Shared/
    │   │   ├── Remotes/
    │   │   └── Assets/
    │   │
    │   ├── ServerScriptService/
    │   │   ├── Bootstrap/
    │   │   ├── Services/
    │   │   ├── Simulation/
    │   │   ├── CorporateAI/
    │   │   ├── IndustrySystems/
    │   │   ├── Economy/
    │   │   └── World/
    │   │
    │   ├── StarterPlayer/
    │   │   └── StarterPlayerScripts/
    │   │       ├── Controllers/
    │   │       ├── UIControllers/
    │   │       └── Input/
    │   │
    │   ├── StarterGui/
    │   │   └── UI/
    │   │
    │   └── Workspace/
    │       └── World/
    │
    ├── assets/
    │   ├── branding/
    │   ├── characters/
    │   ├── employees/
    │   ├── npcs/
    │   ├── office/
    │   ├── buildings/
    │   ├── furniture/
    │   ├── industries/
    │   ├── icons/
    │   ├── ui/
    │   ├── sprites/
    │   ├── animations/
    │   ├── vfx/
    │   └── audio/
    │
    ├── tests/
    │   ├── unit/
    │   ├── integration/
    │   ├── performance/
    │   └── security/
    │
    ├── tools/
    │   ├── development/
    │   ├── data_generation/
    │   ├── simulation_testing/
    │   ├── validation/
    │   └── documentation/
    │
    └── config/
        ├── development/
        ├── staging/
        └── production/

# 10. Development Roadmap

CORPORATE Version 1.0 is divided into five major MVP milestones.

## MVP 1 — The Foundation

**Goal:** Establish one fully functioning player corporation.

Features:
- Company creation and identity.
- Industry selection.
- Starting capital.
- Separate company environment.
- Basic office construction.
- Employee recruitment.
- Salaries and operating expenses.
- Basic revenue generation.
- Company valuation.
- Management dashboard.

**Completion:** A player can establish and operate a functioning company.

## MVP 2 — The Living Corporation

**Goal:** Make the company operate like an actual business.

Features:
- Five departments.
- Employee progression and training.
- Managers.
- Automation.
- Product and service development.
- Research.
- Missions and objectives.
- Financial reports.
- Office progression.
- Persistence and offline earnings.

**Completion:** A company can operate over time with interconnected employees, departments, products and finances.

## MVP 3 — The NPC Corporation

**Goal:** Introduce independently operating NPC competitors.

Features:
- NPC company creation.
- Autonomous management.
- NPC recruitment and workforce.
- NPC financial management.
- NPC product development.
- NPC research.
- NPC expansion.
- Competitive decision-making.

**Completion:** An NPC corporation can independently operate, grow, make mistakes and compete.

## MVP 4 — The Corporate Ecosystem

**Goal:** Build a competitive ecosystem.

Features:
- Multiple NPC corporations.
- Different industries and strategies.
- Shared economic simulation.
- Market competition.
- Corporate rankings.
- Industry leaderboards.
- Public company profiles.
- Player-versus-NPC competition.

**Completion:** Player and NPC corporations compete within the same corporate ecosystem.

## MVP 5 — Early Access Release

**Goal:** Deliver a stable and replayable Version 1.0 experience.

Requirements:
- Complete player company simulation.
- Three playable industries.
- Employees and departments.
- Managers and automation.
- Products and research.
- Financial simulation.
- Autonomous NPC corporations.
- Competitive rankings.
- Reliable persistence.
- Offline progression.
- PC and mobile support.
- Server-authoritative security.
- Performance optimization.
- Release QA.

**Completion:** CORPORATE is ready for its Early Access release.

# 11. Development Principles

1. Build modularly.
2. Complete and test each MVP before advancing.
3. Never create separate fundamental economic rules for players and NPCs.
4. Keep critical gameplay server-authoritative.
5. Maintain a centralized simulation clock and scheduler.
6. Document architectural decisions.
7. Keep persistence safe and versioned.
8. Prioritize performance and mobile compatibility.
9. Do not introduce future features into Version 1.0 without formally revising the scope.

# 12. Project Status

| Area | Status |
|---|---|
| Original game concept | Established |
| Revised game direction | Defined |
| Five-MVP roadmap | Defined |
| Master architecture | Planned |
| Main branch documentation | Initializing |
| MVP 1 implementation | Pending |
| NPC simulation | Planned for MVP 3 |
| Corporate ecosystem | Planned for MVP 4 |
| Early Access release | Planned for MVP 5 |

# 13. Final Product Definition

CORPORATE is a Roblox business management simulation where players build their own corporations while an ecosystem of independently operating NPC corporations competes for economic dominance.

The game combines business strategy, employee management, financial simulation, product development, autonomous corporate AI, idle progression and competitive multiplayer systems.

**The ultimate goal is to create a living corporate world where every company has the opportunity to grow, compete, succeed or fail.**

---

**Document Authority:** This file is the central summarized project reference. Detailed gameplay specifications, technical documentation, implementation plans and testing requirements belong in their respective documentation paths.

When a system changes, update its detailed specification and this master reference whenever the change affects the overall game direction or architecture.

