import 'agent_config.dart';
import 'token_parsers.dart';

/// Central registry of all AI agents supported by somnio.
///
/// Adding a new agent requires only a single [AgentConfig] entry here.
/// No other files need to change.
class AgentRegistry {
  AgentRegistry._(); // coverage:ignore-line

  /// All registered agents.
  ///
  /// Agents that load skills as `<name>/SKILL.md` directories use
  /// [InstallFormat.skillDir]. Those installed as flat markdown before CLI
  /// 3.2.12 (files these agents never load), as Antigravity workflows before
  /// 3.2.15, to a folder the agent never reads (or, for OpenCode, does not
  /// document) before 3.2.17 or 3.4.14, or into a rules folder the agent adds
  /// to every request before 3.3.2, record that
  /// in `legacyInstallFormat` / `legacyInstallPath` /
  /// `legacyExecutionRulesPath`, so update, remove and uninstall migrate or
  /// delete the old layout.
  static const List<AgentConfig> agents = [
    // ── CLI agents (canExecute: true) ─────────────────────────────
    _claude,
    _cursor,
    _gemini,
    _antigravity,
    _codex,
    _auggie,
    _amp,
    _aider,
    _cline,
    _opencode,
    _codebuddy,
    _qwen,
    _kimi,
    // ── IDE-only agents (canExecute: false) ────────────────────────
    _copilot,
    _windsurf,
    _roo,
    _kilocode,
    _amazonq,
  ];

  /// Agents that can execute audits via `somnio run`.
  static List<AgentConfig> get executableAgents =>
      agents.where((a) => a.canExecute).toList();

  /// Agents that support skill installation.
  static List<AgentConfig> get installableAgents => agents.toList();

  /// IDE-only agents (project-scope, no CLI binary).
  static List<AgentConfig> get ideAgents =>
      agents.where((a) => !a.canExecute).toList();

  /// Find an agent by its ID.
  static AgentConfig? findById(String id) {
    for (final agent in agents) {
      if (agent.id == id) return agent;
    }
    return null;
  }

  // ── CLI agent definitions ───────────────────────────────────────

  static const _claude = AgentConfig(
    id: 'claude',
    displayName: 'Claude Code',
    binary: 'claude',
    canExecute: true,
    promptStyle: PromptStyle.flag,
    promptFlag: '-p',
    autoApproveFlags: ['--allowedTools', 'Read,Bash,Glob,Grep,Write'],
    // The claude.ai Google Drive connector, plus ToolSearch to load its
    // deferred tools.
    driveUploadApproveFlags: [
      '--allowedTools',
      'Read,Bash,Glob,Grep,Write,ToolSearch,mcp__claude_ai_Google_Drive',
    ],
    outputFlags: ['--output-format', 'json'],
    models: ['haiku', 'sonnet', 'opus'],
    modelTiers: {'cheap': 'haiku', 'mid': 'sonnet', 'frontier': 'opus'},
    defaultModel: 'haiku',
    fallbackModel: 'haiku',
    installFormat: InstallFormat.skillDir,
    installPath: '{home}/.claude/skills',
    configHome: '{home}/.claude',
    configHomeVariable: 'CLAUDE_CONFIG_DIR',
    // `~/.claude` may be another account's live config directory.
    cleansDefaultConfigHome: false,
    hasPreManifestSkillDirs: true,
    ruleExtension: '.md',
    tokenUsageParser: parseClaudeUsage,
    filePrefix: 'somnio-',
    npmPackage: '@anthropic-ai/claude-code',
    installUrl: 'https://claude.ai/download',
  );

  static const _cursor = AgentConfig(
    id: 'cursor',
    displayName: 'Cursor',
    binary: 'agent',
    canExecute: true,
    promptStyle: PromptStyle.positionalLast,
    autoApproveFlags: ['--print', '--force'],
    outputFlags: ['--output-format', 'json'],
    models: [
      'auto',
      'claude-4.6-opus',
      'claude-4.6-opus-fast',
      'claude-4.6-sonnet',
      'claude-4.5-sonnet',
      'claude-4.5-opus',
      'claude-4.5-haiku',
      'claude-4-sonnet',
      'claude-4-sonnet-1m',
      'composer-1',
      'composer-1.5',
      'gpt-5.3-codex',
      'gpt-5.2-codex',
      'gpt-5.2',
      'gpt-5.1-codex-max',
      'gpt-5.1-codex-mini',
      'gpt-5.1-codex',
      'gpt-5',
      'gpt-5-fast',
      'gpt-5-mini',
      'gpt-5-codex',
      'gemini-3.1-pro',
      'gemini-3-pro',
      'gemini-3-flash',
      'gemini-2.5-flash',
      'grok-code',
      'kimi-k2.5',
    ],
    modelTiers: {
      'cheap': 'claude-4.5-haiku',
      'mid': 'claude-4.6-sonnet',
      'frontier': 'claude-4.6-opus',
    },
    defaultModel: 'auto',
    fallbackModel: 'auto',
    installFormat: InstallFormat.singleFile,
    installPath: '{home}/.cursor/commands',
    executionRulesPath: '{home}/.cursor/somnio_rules',
    ruleExtension: '.md',
    filePrefix: 'somnio-',
    npmPackage: 'cursor-agent',
    installUrl: 'https://cursor.com/cli',
    detectionPaths: [
      '/Applications/Cursor.app',
    ],
  );

  static const _gemini = AgentConfig(
    id: 'gemini',
    displayName: 'Gemini CLI',
    binary: 'gemini',
    canExecute: true,
    promptStyle: PromptStyle.flag,
    promptFlag: '-p',
    autoApproveFlags: ['--yolo'],
    outputFlags: ['-o', 'json'],
    models: [
      'gemini-3-flash',
      'gemini-3.1-pro-preview',
      'gemini-3-pro',
      'gemini-3-flash-preview',
      'gemini-2.5-pro',
      'gemini-2.5-flash',
    ],
    modelTiers: {
      'cheap': 'gemini-3-flash',
      'mid': 'gemini-2.5-pro',
      'frontier': 'gemini-3-pro',
    },
    defaultModel: 'gemini-3-flash',
    fallbackModel: 'gemini-2.5-flash',
    installFormat: InstallFormat.skillDir,
    installPath: '{home}/.gemini/skills',
    legacyInstallFormat: InstallFormat.markdown,
    legacyExecutionRulesPath: '{home}/.gemini/somnio_rules',
    tokenUsageParser: parseGeminiUsage,
    filePrefix: 'somnio_',
    npmPackage: '@google/gemini-cli',
    installUrl: 'https://github.com/google-gemini/gemini-cli',
  );

  static const _antigravity = AgentConfig(
    id: 'antigravity',
    displayName: 'Antigravity',
    installFormat: InstallFormat.skillDir,
    // Antigravity's global skills folder. IDE workflows, which releases before
    // 3.2.15 wrote to `global_workflows/` under the legacy path, stop working
    // on 2026-10-19.
    installPath: '{home}/.gemini/config/skills',
    legacyInstallFormat: InstallFormat.workflow,
    legacyInstallPath: '{home}/.gemini/antigravity',
    legacyExecutionRulesPath: '{home}/.gemini/antigravity/somnio_rules',
    filePrefix: 'somnio_',
    installUrl: 'https://github.com/google-gemini/gemini-cli',
    detectionBinaries: ['agy', 'antigravity'],
  );

  static const _codex = AgentConfig(
    id: 'codex',
    displayName: 'Codex CLI',
    binary: 'codex',
    canExecute: true,
    promptStyle: PromptStyle.subcommand,
    promptFlag: 'exec',
    autoApproveFlags: ['--dangerously-bypass-approvals-and-sandbox'],
    outputFlags: ['--json'],
    models: [
      'gpt-5.3-codex',
      'gpt-5.2-codex',
      'gpt-5.1-codex-max',
      'gpt-5.2',
      'gpt-5.1-codex-mini',
    ],
    modelTiers: {
      'cheap': 'gpt-5.1-codex-mini',
      'mid': 'gpt-5.2-codex',
      'frontier': 'gpt-5.3-codex',
    },
    defaultModel: 'gpt-5.3-codex',
    fallbackModel: 'gpt-5.1-codex-mini',
    installFormat: InstallFormat.skillDir,
    // Codex still scans `$CODEX_HOME/skills` for user skills. The documented
    // `~/.agents/skills` is left alone: skills.sh owns it, and other agents
    // read it too.
    installPath: '{home}/.codex/skills',
    configHome: '{home}/.codex',
    configHomeVariable: 'CODEX_HOME',
    legacyInstallFormat: InstallFormat.markdown,
    legacyExecutionRulesPath: '{home}/.codex/somnio_rules',
    filePrefix: 'somnio',
    npmPackage: '@openai/codex',
    installUrl: 'https://github.com/openai/codex',
  );

  static const _auggie = AgentConfig(
    id: 'auggie',
    displayName: 'Augment Code',
    binary: 'auggie',
    canExecute: true,
    promptStyle: PromptStyle.positionalLast,
    autoApproveFlags: ['--print'],
    outputFlags: ['--output-format', 'json'],
    models: [
      'claude-opus-4-6',
      'claude-sonnet-4-5',
      'claude-opus-4-5',
      'claude-haiku-4-5',
      'gpt-5.3',
      'gpt-5.2',
      'gpt-5.1',
    ],
    modelTiers: {
      'cheap': 'claude-haiku-4-5',
      'mid': 'claude-sonnet-4-5',
      'frontier': 'claude-opus-4-6',
    },
    defaultModel: 'claude-sonnet-4-5',
    fallbackModel: 'claude-haiku-4-5',
    installFormat: InstallFormat.skillDir,
    installPath: '{home}/.augment/skills',
    legacyInstallFormat: InstallFormat.markdown,
    legacyExecutionRulesPath: '{home}/.augment/somnio_rules',
    filePrefix: 'somnio',
    installUrl: 'https://www.augmentcode.com',
    installInstructions:
        '  Download from https://www.augmentcode.com/product/CLI\n'
        '  Or install the VS Code extension and enable CLI access',
  );

  static const _amp = AgentConfig(
    id: 'amp',
    displayName: 'Amp',
    binary: 'amp',
    canExecute: true,
    promptStyle: PromptStyle.flag,
    promptFlag: '-x',
    outputFlags: ['--stream-json'],
    installFormat: InstallFormat.skillDir,
    // Amp's own user folder. `~/.config/agents/skills` and `~/.agents/skills`
    // are read too, but other agents and skills.sh share them. So do both
    // project folders Amp reads (`.agents/skills`, `.claude/skills`), so a
    // project install goes here as well.
    installPath: '{home}/.config/amp/skills',
    globalOnly: true,
    legacyInstallFormat: InstallFormat.markdown,
    legacyInstallPath: '{home}/.amp/skills',
    legacyExecutionRulesPath: '{home}/.amp/somnio_rules',
    filePrefix: 'somnio',
    npmPackage: 'amp',
    installUrl: 'https://ampcode.com',
  );

  static const _aider = AgentConfig(
    id: 'aider',
    displayName: 'Aider',
    binary: 'aider',
    canExecute: true,
    promptStyle: PromptStyle.flag,
    promptFlag: '--message',
    autoApproveFlags: ['--yes-always'],
    installFormat: InstallFormat.markdown,
    installPath: '{home}/.aider/skills',
    executionRulesPath: '{home}/.aider/somnio_rules',
    filePrefix: 'somnio',
    installUrl: 'https://aider.chat',
    installInstructions: '  pip install aider-chat\n'
        '  Or visit: https://aider.chat/docs/install.html',
  );

  static const _cline = AgentConfig(
    id: 'cline',
    displayName: 'Cline',
    binary: 'cline',
    canExecute: true,
    promptStyle: PromptStyle.positionalLast,
    autoApproveFlags: ['-y'],
    outputFlags: ['--json'],
    installFormat: InstallFormat.skillDir,
    installPath: '{home}/.cline/skills',
    legacyInstallFormat: InstallFormat.markdown,
    legacyExecutionRulesPath: '{home}/.cline/somnio_rules',
    filePrefix: 'somnio',
    npmPackage: 'cline',
    installUrl: 'https://cline.bot',
  );

  static const _opencode = AgentConfig(
    id: 'opencode',
    displayName: 'OpenCode',
    binary: 'opencode',
    canExecute: true,
    promptStyle: PromptStyle.flag,
    promptFlag: '-p',
    outputFlags: ['-f', 'json'],
    installFormat: InstallFormat.skillDir,
    // OpenCode's documented global skills folder, under its config folder
    // `$XDG_CONFIG_HOME/opencode`. Releases before 3.4.14 wrote to
    // `~/.opencode/skills`, which OpenCode only reads through undocumented
    // config-folder discovery. The project folder stays `.opencode/skills`.
    installPath: '{home}/.config/opencode/skills',
    projectInstallPath: '{home}/.opencode/skills',
    configHome: '{home}/.config',
    configHomeVariable: 'XDG_CONFIG_HOME',
    legacyInstallFormat: InstallFormat.markdown,
    legacyInstallPath: '{home}/.opencode/skills',
    legacyExecutionRulesPath: '{home}/.opencode/somnio_rules',
    filePrefix: 'somnio',
    installUrl: 'https://opencode.ai',
    installInstructions: '  go install github.com/opencode-ai/opencode@latest\n'
        '  Or visit: https://opencode.ai',
  );

  static const _codebuddy = AgentConfig(
    id: 'codebuddy',
    displayName: 'CodeBuddy',
    binary: 'codebuddy',
    canExecute: true,
    promptStyle: PromptStyle.flag,
    promptFlag: '-p',
    autoApproveFlags: ['--dangerously-skip-permissions'],
    outputFlags: ['--output-format', 'json'],
    installFormat: InstallFormat.skillDir,
    installPath: '{home}/.codebuddy/skills',
    legacyInstallFormat: InstallFormat.markdown,
    legacyExecutionRulesPath: '{home}/.codebuddy/somnio_rules',
    filePrefix: 'somnio',
    installUrl: 'https://codebuddy.dev',
    installInstructions: '  Download from https://codebuddy.dev\n'
        '  Or: npm install -g @anthropic-ai/codebuddy (if available)',
  );

  static const _qwen = AgentConfig(
    id: 'qwen',
    displayName: 'Qwen CLI',
    binary: 'qwen',
    canExecute: true,
    promptStyle: PromptStyle.flag,
    promptFlag: '-p',
    autoApproveFlags: ['--yolo'],
    outputFlags: ['--output-format', 'json'],
    models: [
      'qwen3-coder-plus',
      'qwen3-coder-next',
      'qwen3-5-plus',
    ],
    modelTiers: {
      'cheap': 'qwen3-coder-next',
      'mid': 'qwen3-coder-plus',
      'frontier': 'qwen3-5-plus',
    },
    defaultModel: 'qwen3-coder-plus',
    fallbackModel: 'qwen3-coder-next',
    installFormat: InstallFormat.skillDir,
    installPath: '{home}/.qwen/skills',
    legacyInstallFormat: InstallFormat.markdown,
    legacyExecutionRulesPath: '{home}/.qwen/somnio_rules',
    filePrefix: 'somnio',
    npmPackage: 'qwen-code',
    installUrl: 'https://qwen.ai',
  );

  static const _kimi = AgentConfig(
    id: 'kimi',
    displayName: 'Kimi Code',
    binary: 'kimi',
    canExecute: true,
    promptStyle: PromptStyle.flag,
    // `kimi -p` runs under the `auto` permission policy and rejects `--yolo`
    // and `--auto`, so it takes no approve flags.
    promptFlag: '-p',
    installFormat: InstallFormat.skillDir,
    // Kimi Code's own user skills folder. It also reads `~/.agents/skills`,
    // which skills.sh and other agents share.
    installPath: '{home}/.kimi-code/skills',
    configHome: '{home}/.kimi-code',
    configHomeVariable: 'KIMI_CODE_HOME',
    // `KIMI_CODE_HOME` isolates profiles, and no earlier release installed
    // into `~/.kimi-code`, so its skills are left alone while it is relocated.
    cleansDefaultConfigHome: false,
    // Kimi Code loads flat `<name>.md` skills as well as directories, and no
    // release wrote here without a manifest.
    installsOnlyWithManifest: true,
    // Kimi Code reads project skills only at the git root.
    projectInstallAtGitRoot: true,
    filePrefix: 'somnio',
    npmPackage: '@moonshot-ai/kimi-code',
    installUrl: 'https://github.com/MoonshotAI/kimi-code',
    installInstructions:
        '  curl -fsSL https://code.kimi.com/kimi-code/install.sh | bash\n'
        '  Or: npm install -g @moonshot-ai/kimi-code',
  );

  // ── IDE-only agent definitions ──────────────────────────────────

  static const _copilot = AgentConfig(
    id: 'copilot',
    displayName: 'GitHub Copilot',
    installFormat: InstallFormat.skillDir,
    installPath: '{home}/.copilot/skills',
    projectInstallPath: '{home}/.github/skills',
    legacyInstallFormat: InstallFormat.markdown,
    legacyInstallPath: '{home}/.copilot/agents',
    filePrefix: 'somnio',
    installUrl: 'https://github.com/features/copilot',
  );

  static const _windsurf = AgentConfig(
    id: 'windsurf',
    displayName: 'Windsurf',
    installFormat: InstallFormat.skillDir,
    // Skills, not workflows: workflows are capped at 12,000 characters.
    installPath: '{home}/.codeium/windsurf/skills',
    projectInstallPath: '{home}/.windsurf/skills',
    legacyInstallFormat: InstallFormat.markdown,
    legacyInstallPath: '{home}/.windsurf/workflows',
    filePrefix: 'somnio',
    installUrl: 'https://windsurf.com',
  );

  static const _roo = AgentConfig(
    id: 'roo',
    displayName: 'Roo Code',
    installFormat: InstallFormat.skillDir,
    // Skills, not rules: Roo Code adds every file under `.roo/rules` to the
    // system prompt of every request, and loads skills only on demand.
    installPath: '{home}/.roo/skills',
    legacyInstallFormat: InstallFormat.markdown,
    legacyInstallPath: '{home}/.roo/rules',
    filePrefix: 'somnio',
    installUrl: 'https://roocode.com',
  );

  static const _kilocode = AgentConfig(
    id: 'kilocode',
    displayName: 'Kilo Code',
    installFormat: InstallFormat.skillDir,
    // Skills, not rules: Kilo Code adds every `.md` in `.kilocode/rules` to
    // the instructions of every request, and loads skills only on demand.
    // `.kilocode`, not the `.kilo` its docs now show: Kilo still treats
    // `~/.kilocode` as a config folder and scans `{skill,skills}/**/SKILL.md`
    // in it (`paths.ts`), and it is where earlier releases installed.
    installPath: '{home}/.kilocode/skills',
    legacyInstallFormat: InstallFormat.markdown,
    legacyInstallPath: '{home}/.kilocode/rules',
    filePrefix: 'somnio',
    installUrl: 'https://kilocode.ai',
  );

  static const _amazonq = AgentConfig(
    id: 'amazonq',
    displayName: 'Amazon Q',
    installFormat: InstallFormat.markdown,
    // Global prompts; the Q CLI also reads `<cwd>/.amazonq/prompts`.
    installPath: '{home}/.aws/amazonq/prompts',
    projectInstallPath: '{home}/.amazonq/prompts',
    legacyInstallPath: '{home}/.amazonq/prompts',
    filePrefix: 'somnio',
    installUrl: 'https://aws.amazon.com/q/developer/',
  );
}
