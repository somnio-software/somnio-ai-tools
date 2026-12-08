import 'skill_bundle.dart';
import 'workflow_skill.dart';

/// Static registry of all available skill bundles.
///
/// Each bundle maps to a set of source files in `skills/` and defines
/// how they are installed into each agent.
class SkillRegistry {
  SkillRegistry._(); // coverage:ignore-line

  /// All registered skill bundles.
  static const List<SkillBundle> skills = [
    SkillBundle(
      id: 'flutter_health',
      name: 'flutter-health-audit',
      aliases: ['somnio-fh', 'fh'],
      displayName: 'Flutter Project Health Audit',
      description: 'Execute a comprehensive Flutter Project Health Audit. '
          'Analyzes tech stack, architecture, state management, testing, '
          'code quality, CI/CD, and documentation. Produces a '
          'shareable Markdown report with section scores and weighted '
          'overall score.',
      planRelativePath: 'skills/flutter-health-audit/SKILL.md',
      rulesDirectory: 'skills/flutter-health-audit/references',
      workflowPath:
          'skills/flutter-health-audit/.agent/workflows/flutter_health_audit.md',
      templatePath: 'skills/flutter-health-audit/assets/report-template.md',
      agentsDirectory: 'skills/flutter-health-audit/agents',
    ),
    SkillBundle(
      id: 'angular_health',
      name: 'angular-health-audit',
      aliases: ['somnio-ah', 'ah'],
      displayName: 'Angular Project Health Audit',
      description: 'Execute a comprehensive modern Angular (2+/Angular CLI, '
          'TypeScript) Project Health Audit. Analyzes tech stack, '
          'module/component architecture, state & data flow (services/'
          'RxJS), change detection, build & bundle pipeline, testing, '
          'code quality, CI/CD, AI harness, and documentation. Produces '
          'a report with section scores and weighted overall score.',
      planRelativePath: 'skills/angular-health-audit/SKILL.md',
      rulesDirectory: 'skills/angular-health-audit/references',
      workflowPath:
          'skills/angular-health-audit/.agent/workflows/angular_health_audit.md',
      templatePath: 'skills/angular-health-audit/assets/report-template.md',
      agentsDirectory: 'skills/angular-health-audit/agents',
    ),
    SkillBundle(
      id: 'flutter_plan',
      name: 'flutter-best-practices',
      aliases: ['somnio-fp', 'fp'],
      displayName: 'Flutter Best Practices Check',
      description: 'Execute a micro-level Flutter code quality audit. '
          'Validates code against live GitHub standards for testing, '
          'architecture, and code implementation. Produces a detailed '
          'violations report with prioritized action plan.',
      planRelativePath: 'skills/flutter-best-practices/SKILL.md',
      rulesDirectory: 'skills/flutter-best-practices/references',
      workflowPath:
          'skills/flutter-best-practices/.agent/workflows/flutter_best_practices.md',
      templatePath: 'skills/flutter-best-practices/assets/report-template.md',
      agentsDirectory: 'skills/flutter-best-practices/agents',
    ),
    SkillBundle(
      id: 'soc2_audit',
      name: 'soc2-audit',
      aliases: ['somnio-s2', 's2'],
      displayName: 'SOC 2 Readiness Audit',
      description: 'Execute a framework-agnostic, whole-project SOC 2 '
          'readiness audit. Inspects the repository/application for '
          'evidence of the Trust Services Criteria (Common Criteria '
          'security plus Availability, Confidentiality, Processing '
          'Integrity, and Privacy), scores readiness per criterion, '
          'maps gaps to control refs, and produces a prioritized '
          'remediation plan with an overall readiness score and band. '
          'Read-only; secrets are redacted.',
      planRelativePath: 'skills/soc2-audit/SKILL.md',
      rulesDirectory: 'skills/soc2-audit/references',
      workflowPath: 'skills/soc2-audit/.agent/workflows/soc2_audit.md',
      templatePath: 'skills/soc2-audit/assets/report-template.md',
      agentsDirectory: 'skills/soc2-audit/agents',
    ),
    SkillBundle(
      id: 'nestjs_health',
      name: 'nestjs-health-audit',
      aliases: ['somnio-nh', 'nh'],
      displayName: 'NestJS Project Health Audit',
      description: 'Execute a comprehensive NestJS Project Health Audit. '
          'Analyzes tech stack, architecture, API design, data layer, '
          'testing, code quality, CI/CD, and documentation. '
          'Produces a shareable Markdown report with section scores and '
          'weighted overall score.',
      planRelativePath: 'skills/nestjs-health-audit/SKILL.md',
      rulesDirectory: 'skills/nestjs-health-audit/references',
      workflowPath:
          'skills/nestjs-health-audit/.agent/workflows/nestjs_health_audit.md',
      templatePath: 'skills/nestjs-health-audit/assets/report-template.md',
      agentsDirectory: 'skills/nestjs-health-audit/agents',
    ),
    SkillBundle(
      id: 'angularjs_plan',
      name: 'angularjs-best-practices',
      aliases: ['somnio-ajp', 'ajp'],
      displayName: 'AngularJS Best Practices Check',
      description: 'Execute a micro-level AngularJS (Angular 1.x) code quality '
          'audit. Validates code against standards for module, '
          'controller, and directive architecture, \$scope and binding '
          'patterns, services and \$http data flow, digest-cycle '
          'performance, minification-safe DI, and Karma/Jasmine testing. '
          'Produces a detailed violations report with a prioritized '
          'action plan.',
      planRelativePath: 'skills/angularjs-best-practices/SKILL.md',
      rulesDirectory: 'skills/angularjs-best-practices/references',
      workflowPath:
          'skills/angularjs-best-practices/.agent/workflows/angularjs_best_practices.md',
      templatePath: 'skills/angularjs-best-practices/assets/report-template.md',
      agentsDirectory: 'skills/angularjs-best-practices/agents',
    ),
    SkillBundle(
      id: 'nestjs_plan',
      name: 'nestjs-best-practices',
      aliases: ['somnio-np', 'np'],
      displayName: 'NestJS Best Practices Check',
      description: 'Execute a micro-level NestJS code quality audit. '
          'Validates code against live GitHub standards for testing, '
          'architecture, DTO validation, error handling, and code '
          'implementation. Produces a detailed violations report with '
          'prioritized action plan.',
      planRelativePath: 'skills/nestjs-best-practices/SKILL.md',
      rulesDirectory: 'skills/nestjs-best-practices/references',
      workflowPath:
          'skills/nestjs-best-practices/.agent/workflows/nestjs_best_practices.md',
      templatePath: 'skills/nestjs-best-practices/assets/report-template.md',
      agentsDirectory: 'skills/nestjs-best-practices/agents',
    ),
    SkillBundle(
      id: 'angular_plan',
      name: 'angular-best-practices',
      aliases: ['somnio-ap', 'ap'],
      displayName: 'Angular Best Practices Check',
      description: 'Execute a micro-level modern Angular (2+) code quality '
          'audit. Validates code against standards for component and '
          'module architecture, RxJS and state management, change-'
          'detection performance, TypeScript strictness and template '
          'type-checking, and testing. Produces a detailed violations '
          'report with a prioritized action plan.',
      planRelativePath: 'skills/angular-best-practices/SKILL.md',
      rulesDirectory: 'skills/angular-best-practices/references',
      workflowPath:
          'skills/angular-best-practices/.agent/workflows/angular_best_practices.md',
      templatePath: 'skills/angular-best-practices/assets/report-template.md',
      agentsDirectory: 'skills/angular-best-practices/agents',
    ),
    SkillBundle(
      id: 'react_health',
      name: 'react-health-audit',
      aliases: ['somnio-rh', 'rh'],
      displayName: 'React Project Health Audit',
      description: 'Execute a comprehensive React Project Health Audit. '
          'Analyzes tech stack, architecture, state management, testing, '
          'code quality, CI/CD, and documentation. Produces a '
          'shareable Markdown report with section scores and weighted '
          'overall score.',
      planRelativePath: 'skills/react-health-audit/SKILL.md',
      rulesDirectory: 'skills/react-health-audit/references',
      workflowPath:
          'skills/react-health-audit/.agent/workflows/react_health_audit.md',
      templatePath: 'skills/react-health-audit/assets/report-template.md',
      agentsDirectory: 'skills/react-health-audit/agents',
    ),
    SkillBundle(
      id: 'angularjs_health',
      name: 'angularjs-health-audit',
      aliases: ['somnio-ajh', 'ajh'],
      displayName: 'AngularJS Project Health Audit',
      description: 'Execute a comprehensive AngularJS (Angular 1.x) Project '
          'Health Audit. Analyzes tech stack & runtime, module/component '
          'architecture, state & data flow, templating & DOM patterns, '
          'build & asset pipeline, testing, code quality, CI/CD, AI '
          'harness, and documentation — calibrated for legacy Angular '
          '1.x (controllers, directives, services, \$scope, Bower). '
          'Produces a report with section scores and a weighted overall '
          'score.',
      planRelativePath: 'skills/angularjs-health-audit/SKILL.md',
      rulesDirectory: 'skills/angularjs-health-audit/references',
      workflowPath:
          'skills/angularjs-health-audit/.agent/workflows/angularjs_health_audit.md',
      templatePath: 'skills/angularjs-health-audit/assets/report-template.md',
      agentsDirectory: 'skills/angularjs-health-audit/agents',
    ),
    SkillBundle(
      id: 'react_plan',
      name: 'react-best-practices',
      aliases: ['somnio-rp', 'rp'],
      displayName: 'React Best Practices Check',
      description: 'Execute a micro-level React code quality audit. '
          'Validates code against live GitHub standards for testing, '
          'component architecture, hooks patterns, state management, '
          'and TypeScript. Produces a detailed violations report with '
          'prioritized action plan.',
      planRelativePath: 'skills/react-best-practices/SKILL.md',
      rulesDirectory: 'skills/react-best-practices/references',
      workflowPath:
          'skills/react-best-practices/.agent/workflows/react_best_practices.md',
      templatePath: 'skills/react-best-practices/assets/report-template.md',
      agentsDirectory: 'skills/react-best-practices/agents',
    ),
    SkillBundle(
      id: 'python_health',
      name: 'python-health-audit',
      aliases: ['somnio-ph', 'ph'],
      displayName: 'Python Project Health Audit',
      description: 'Execute a comprehensive Python Project Health Audit. '
          'Analyzes tech stack, architecture, API/interface design, '
          'data layer, testing, code quality, CI/CD, and documentation. '
          'Produces a shareable Markdown report with section scores and '
          'weighted overall score.',
      planRelativePath: 'skills/python-health-audit/SKILL.md',
      rulesDirectory: 'skills/python-health-audit/references',
      workflowPath:
          'skills/python-health-audit/.agent/workflows/python_health_audit.md',
      templatePath: 'skills/python-health-audit/assets/report-template.md',
      agentsDirectory: 'skills/python-health-audit/agents',
    ),
    SkillBundle(
      id: 'iso27001_audit',
      name: 'iso27001-audit',
      aliases: ['somnio-iso', 'iso'],
      displayName: 'ISO 27001 Readiness Audit',
      description: 'Execute a framework-agnostic, whole-project ISO/IEC '
          '27001:2022 readiness audit. Inspects the repository/'
          'application for evidence of an ISMS and Annex A controls '
          '(organizational, people, physical, technological), scores '
          'readiness per control theme, maps gaps to Annex A refs, and '
          'produces a prioritized remediation plan plus a Statement-of-'
          'Applicability starter, with an overall readiness score and '
          'band. Read-only; secrets are redacted.',
      planRelativePath: 'skills/iso27001-audit/SKILL.md',
      rulesDirectory: 'skills/iso27001-audit/references',
      workflowPath: 'skills/iso27001-audit/.agent/workflows/iso27001_audit.md',
      templatePath: 'skills/iso27001-audit/assets/report-template.md',
      agentsDirectory: 'skills/iso27001-audit/agents',
    ),
    SkillBundle(
      id: 'python_plan',
      name: 'python-best-practices',
      aliases: ['somnio-pp', 'pp'],
      displayName: 'Python Best Practices Check',
      description: 'Execute a micro-level Python code quality audit. '
          'Validates code against live GitHub standards for typing, '
          'code style, function design, data validation, error handling, '
          'module structure, and testing. Produces a detailed violations '
          'report with prioritized action plan.',
      planRelativePath: 'skills/python-best-practices/SKILL.md',
      rulesDirectory: 'skills/python-best-practices/references',
      workflowPath:
          'skills/python-best-practices/.agent/workflows/python_best_practices.md',
      templatePath: 'skills/python-best-practices/assets/report-template.md',
      agentsDirectory: 'skills/python-best-practices/agents',
    ),
    SkillBundle(
      id: 'dotnet_health',
      name: 'dotnet-health-audit',
      aliases: ['somnio-dh', 'dh'],
      displayName: '.NET Project Health Audit',
      description: 'Execute a comprehensive .NET / ASP.NET Core Project Health '
          'Audit. Analyzes tech stack, architecture, API design, data '
          'layer, testing, code quality, CI/CD, and documentation. '
          'Produces a shareable Markdown report with section scores and '
          'weighted overall score.',
      planRelativePath: 'skills/dotnet-health-audit/SKILL.md',
      rulesDirectory: 'skills/dotnet-health-audit/references',
      workflowPath:
          'skills/dotnet-health-audit/.agent/workflows/dotnet_health_audit.md',
      templatePath: 'skills/dotnet-health-audit/assets/report-template.md',
      agentsDirectory: 'skills/dotnet-health-audit/agents',
    ),
    SkillBundle(
      id: 'dotnet_plan',
      name: 'dotnet-best-practices',
      aliases: ['somnio-dp', 'dp'],
      displayName: '.NET Best Practices Check',
      description:
          'Execute a micro-level .NET / ASP.NET Core code quality audit. '
          'Validates code against live GitHub standards for testing, '
          'architecture compliance, code standards, DTO validation, and '
          'error handling. Produces a detailed violations report with '
          'prioritized action plan.',
      planRelativePath: 'skills/dotnet-best-practices/SKILL.md',
      rulesDirectory: 'skills/dotnet-best-practices/references',
      workflowPath:
          'skills/dotnet-best-practices/.agent/workflows/dotnet_best_practices.md',
      templatePath: 'skills/dotnet-best-practices/assets/report-template.md',
      agentsDirectory: 'skills/dotnet-best-practices/agents',
    ),
    SkillBundle(
      id: 'nextjs_health',
      name: 'nextjs-health-audit',
      aliases: ['somnio-nxh', 'nxh'],
      displayName: 'Next.js Project Health Audit',
      description: 'Execute a comprehensive Next.js Project Health Audit. '
          'Analyzes tech stack (with a live advisory lookup for the '
          'installed next/react versions), App Router architecture, '
          'server/client data flow, testing, code quality, performance, '
          'CI/CD, AI harness, and documentation. Produces a report with '
          'section scores and a weighted overall score.',
      planRelativePath: 'skills/nextjs-health-audit/SKILL.md',
      rulesDirectory: 'skills/nextjs-health-audit/references',
      workflowPath:
          'skills/nextjs-health-audit/.agent/workflows/nextjs_health_audit.md',
      templatePath: 'skills/nextjs-health-audit/assets/report-template.md',
      agentsDirectory: 'skills/nextjs-health-audit/agents',
    ),
    SkillBundle(
      id: 'nextjs_plan',
      name: 'nextjs-best-practices',
      aliases: ['somnio-nxp', 'nxp'],
      displayName: 'Next.js Best Practices Check',
      description: 'Execute a micro-level Next.js code quality audit against '
          'the docs of the installed version. Validates App Router '
          'architecture, Server/Client Component boundaries, data '
          'fetching and caching, Server Actions and Route Handlers, '
          'rendering performance, testing, and TypeScript. Produces a '
          'detailed violations report with a prioritized action plan.',
      planRelativePath: 'skills/nextjs-best-practices/SKILL.md',
      rulesDirectory: 'skills/nextjs-best-practices/references',
      workflowPath:
          'skills/nextjs-best-practices/.agent/workflows/nextjs_best_practices.md',
      templatePath: 'skills/nextjs-best-practices/assets/report-template.md',
      agentsDirectory: 'skills/nextjs-best-practices/agents',
    ),
    SkillBundle(
      id: 'nextjs_security_audit',
      name: 'nextjs-security-audit',
      aliases: ['somnio-nxs', 'nxs'],
      displayName: 'Next.js Security Audit',
      description: 'Execute a Next.js Security Audit. Checks the installed '
          'next, react and dependency versions against live advisory '
          'sources (OSV, GitHub Advisory Database, Next.js advisories, '
          'end-of-life data), package manager and supply-chain hardening '
          '(pnpm), secrets and NEXT_PUBLIC_ exposure, Server Actions, '
          'Route Handlers, middleware and security headers. Produces a '
          'severity-classified, scored report.',
      planRelativePath: 'skills/nextjs-security-audit/SKILL.md',
      rulesDirectory: 'skills/nextjs-security-audit/references',
      workflowPath:
          'skills/nextjs-security-audit/.agent/workflows/nextjs_security_audit.md',
      templatePath: 'skills/nextjs-security-audit/assets/report-template.md',
      agentsDirectory: 'skills/nextjs-security-audit/agents',
    ),
    SkillBundle(
      id: 'security_audit',
      name: 'security-audit',
      aliases: ['somnio-sa', 'sa'],
      displayName: 'Security Audit',
      description:
          'Execute a comprehensive, framework-agnostic Security Audit. '
          'Detects project type at runtime and adapts security checks '
          'accordingly. Analyzes sensitive files, source code secrets, '
          'and dependency vulnerabilities. Produces a severity-classified '
          'report.',
      planRelativePath: 'skills/security-audit/SKILL.md',
      rulesDirectory: 'skills/security-audit/references',
      workflowPath: 'skills/security-audit/.agent/workflows/security_audit.md',
      templatePath: 'skills/security-audit/assets/report-template.md',
      agentsDirectory: 'skills/security-audit/agents',
    ),
    SkillBundle(
      id: 'harness_audit',
      name: 'harness-audit',
      aliases: ['somnio-ha', 'ha'],
      displayName: 'Harness Audit',
      description: 'Audit how complete the AI coding harness of a project is — '
          'CLAUDE.md, .claude/rules, settings.json permissions and '
          'hooks, commands/skills, agents, and the autotest-to-PR '
          'lifecycle — and return a score out of 100 with a band '
          'reading and a prioritized action plan. Framework-agnostic.',
      planRelativePath: 'skills/harness-audit/SKILL.md',
      rulesDirectory: 'skills/harness-audit/references',
      workflowPath: 'skills/harness-audit/.agent/workflows/harness_audit.md',
      templatePath: 'skills/harness-audit/assets/report-template.md',
      agentsDirectory: 'skills/harness-audit/agents',
    ),
    SkillBundle(
      id: 'architecture_audit',
      name: 'architecture-audit',
      aliases: ['somnio-aa', 'aa'],
      displayName: 'Architecture Audit',
      description: 'Audit a codebase against a written modular architecture '
          'standard — module roles, allowed dependencies, feature '
          'isolation, composition and navigation, and which rules tools '
          'enforce — in proportion to its size and team (Compact, '
          'Standard or Large profile), and return a score out of 100 '
          'with a maturity band and a staged remediation plan. Measures '
          'Dart/Flutter, TypeScript/JavaScript and Python import graphs '
          'with a fixed script.',
      planRelativePath: 'skills/architecture-audit/SKILL.md',
      rulesDirectory: 'skills/architecture-audit/references',
      workflowPath:
          'skills/architecture-audit/.agent/workflows/architecture_audit.md',
      templatePath: 'skills/architecture-audit/assets/report-template.md',
      agentsDirectory: 'skills/architecture-audit/agents',
    ),
  ];

  /// Workflow skill bundles (standalone markdown, no YAML rules).
  ///
  /// Installed to all agents as slash commands.
  static const List<WorkflowSkill> workflowSkills = [
    WorkflowSkill(
      id: 'clockify_tracker',
      name: 'clockify-tracker',
      displayName: 'Clockify Tracker',
      description:
          'Manages Clockify time tracking via the official Clockify REST '
          'API (v1): list workspaces and projects, create time entries '
          'with correct UTC timestamps.',
      planRelativePath: 'skills/clockify-tracker/SKILL.md',
    ),
    WorkflowSkill(
      id: 'git_commit_format',
      name: 'git-commit-format',
      displayName: 'Git Commit Format',
      description: 'Generates properly formatted Git commit messages (title + '
          'description) following Conventional Commits.',
      planRelativePath: 'skills/git-commit-format/SKILL.md',
    ),
    WorkflowSkill(
      id: 'git_branch_format',
      name: 'git-branch-format',
      displayName: 'Git Branch Format',
      description: 'Generates properly formatted Git branch names following '
          'project conventions.',
      planRelativePath: 'skills/git-branch-format/SKILL.md',
    ),
    WorkflowSkill(
      id: 'git_pr_format',
      name: 'git-pr-format',
      displayName: 'Git PR Format',
      description: 'Generates properly formatted pull request titles and '
          'descriptions, with no AI attribution.',
      planRelativePath: 'skills/git-pr-format/SKILL.md',
    ),
    WorkflowSkill(
      id: 'workflow_builder',
      name: 'workflow-builder',
      displayName: 'Workflow Builder',
      description:
          'Create and execute custom, repeatable workflows with multiple '
          'steps that can each use different AI models and run in '
          'parallel waves.',
      planRelativePath: 'skills/workflow-builder/SKILL.md',
      referencesRelativePath: 'skills/workflow-builder/references',
    ),
    WorkflowSkill(
      id: 'dart_model_from_json',
      name: 'dart-model-from-json',
      displayName: 'Dart Model from JSON',
      description: 'Generates Dart model classes from a JSON structure using '
          'json_annotation and equatable. Includes copyWith, fromJson, '
          'toJson, and Equatable props. Handles nested objects and arrays.',
      planRelativePath: 'skills/dart-model-from-json/SKILL.md',
    ),
    WorkflowSkill(
      id: 'optimize_claude_config',
      name: 'optimize-claude-config',
      displayName: 'Optimize Claude Config',
      description:
          "Audits and optimizes a repository's Claude Code configuration so "
          'path-scoped rules load lazily and CLAUDE.md stays a lightweight '
          'always-loaded index. Migrates rule frontmatter to the native '
          'lazy-load paths: form, validates every glob against the real file '
          'tree (catching stale and over-broad patterns), slims redundant '
          'CLAUDE.md content, and installs the read-not-create hook. Runs '
          'audit-first with confirmation; pass --audit-only to skip applying.',
      planRelativePath: 'skills/optimize-claude-config/SKILL.md',
    ),
    WorkflowSkill(
      id: 'dora_metrics',
      name: 'dora-metrics',
      displayName: 'DORA Metrics',
      description:
          'Fetches DORA Deployment Frequency and Lead Time for Changes from '
          'the GitHub, GitLab or Bitbucket API (never local git), per '
          'project and per repo. Reads a project-to-repos mapping, prompts '
          'for missing projects instead of guessing, verifies provider auth, '
          'and reports both metrics with '
          'process-gap warnings. Use when asked to run or update DORA '
          'metrics, measure deployment frequency or lead time for a '
          'project, or generate the biweekly metrics report.',
      planRelativePath: 'skills/dora-metrics/SKILL.md',
      assetDirectories: [
        'skills/dora-metrics/scripts',
        'skills/dora-metrics/config',
        'skills/dora-metrics/agents',
        'skills/dora-metrics/assets',
      ],
      referencesRelativePath: 'skills/dora-metrics/references',
    ),
    WorkflowSkill(
      id: 'weekly_audit_triage',
      name: 'weekly-audit-triage',
      displayName: 'Weekly Audit Triage',
      description:
          'Turns the Monday audit reports of each repository into Jira '
          'tasks without duplicating earlier runs (fingerprint labels), one '
          'task per project per run with children for the small fixes. Each '
          'repository declares its Jira project, Drive folder and apps in '
          'its own .claude/weekly-audit.json.',
      planRelativePath: 'skills/weekly-audit-triage/SKILL.md',
      assetDirectories: ['skills/weekly-audit-triage/scripts'],
      referencesRelativePath: 'skills/weekly-audit-triage/references',
    ),
    WorkflowSkill(
      id: 'weekly_audit_fixer',
      name: 'weekly-audit-fixer',
      displayName: 'Weekly Audit Fixer',
      description:
          'Opens one ready-for-review pull request per Jira ticket labelled '
          'audit-auto-fixable and audit-approved (and also the '
          "audit-auto-fixable tickets created that day when the repository's "
          'config sets auto_approve), using the base branch and verification '
          "commands of the repository's "
          '.claude/weekly-audit.json. A gate script and the '
          "repository's code-reviewer agent pass the exact commit before it "
          'is pushed. Never merges or changes a ticket status.',
      planRelativePath: 'skills/weekly-audit-fixer/SKILL.md',
      assetDirectories: ['skills/weekly-audit-fixer/scripts'],
    ),
    WorkflowSkill(
      id: 'weekly_audit_ledger',
      name: 'weekly-audit-ledger',
      displayName: 'Weekly Audit Ledger',
      description:
          'Lists what the weekly audits wait on people for: tickets without '
          'audit-approved or audit-auto-approved, fixer PRs without review, '
          'and tickets whose '
          'finding may be gone. Read-only.',
      planRelativePath: 'skills/weekly-audit-ledger/SKILL.md',
      assetDirectories: ['skills/weekly-audit-ledger/scripts'],
    ),
    WorkflowSkill(
      id: 'dependabot_review',
      name: 'dependabot-review',
      displayName: 'Dependabot Review',
      description:
          'Leaves one comment per open Dependabot pull request with a '
          'verdict (ready to merge, needs work or block) and its reason: CI '
          'on the head SHA and, for a major, its breaking changes against '
          "the repository's usages, peers and module format. Never merges, "
          'approves or closes, and never sends a Dependabot command.',
      planRelativePath: 'skills/dependabot-review/SKILL.md',
      assetDirectories: ['skills/dependabot-review/scripts'],
    ),
  ];

  /// Find a skill bundle by its ID.
  static SkillBundle? findById(String id) {
    for (final skill in skills) {
      if (skill.id == id) return skill;
    }
    return null;
  }

  /// Find a skill bundle by its name or alias.
  static SkillBundle? findByName(String name) {
    for (final skill in skills) {
      if (skill.name == name) return skill;
      if (skill.aliases.contains(name)) return skill;
    }
    return null;
  }

  /// Find a workflow skill by its id or name.
  static WorkflowSkill? findWorkflowById(String idOrName) {
    for (final skill in workflowSkills) {
      if (skill.id == idOrName || skill.name == idOrName) return skill;
    }
    return null;
  }

  /// Returns unique technology display names derived from registered bundles.
  ///
  /// Driven entirely by [SkillBundle.techDisplayName], so adding a new
  /// tech via `somnio add` automatically surfaces it.
  static List<String> get technologies {
    final techs = <String>{};
    for (final skill in skills) {
      techs.add(skill.techDisplayName);
    }
    return techs.toList()..sort();
  }

  /// Returns bundles matching the given technology display names.
  static List<SkillBundle> byTechnologies(List<String> techNames) {
    return skills.where((s) => techNames.contains(s.techDisplayName)).toList();
  }
}
