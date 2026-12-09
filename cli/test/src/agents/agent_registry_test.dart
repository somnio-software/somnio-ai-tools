import 'package:somnio/src/agents/agent_config.dart';
import 'package:somnio/src/agents/agent_registry.dart';
import 'package:test/test.dart';

void main() {
  group('AgentRegistry', () {
    test('only Claude Code can upload reports from somnio run', () {
      final uploaders = AgentRegistry.agents
          .where((a) => a.supportsDriveUpload)
          .map((a) => a.id);
      expect(uploaders, ['claude']);

      final claude = AgentRegistry.findById('claude')!;
      final tools = claude.driveUploadApproveFlags.last.split(',');
      expect(tools, containsAll(['ToolSearch', 'mcp__claude_ai_Google_Drive']));
      expect(
        tools,
        containsAll(claude.autoApproveFlags.last.split(',')),
        reason: 'the upload step keeps the regular step tools',
      );
    });

    test('only Claude Code wrote skill folders before the manifest', () {
      expect(
        AgentRegistry.agents
            .where((a) => a.hasPreManifestSkillDirs)
            .map((a) => a.id),
        ['claude'],
        reason: 'uninstall --skills removes unrecorded folders by name for '
            "these agents, where a user's own skill can't be told from an "
            'install; a later agent never had an install without a manifest',
      );
    });

    test('only Kimi Code keeps everything no manifest records', () {
      expect(
        AgentRegistry.agents
            .where((a) => a.installsOnlyWithManifest)
            .map((a) => a.id),
        ['kimi'],
        reason: 'the earlier agents still have flat files from releases '
            'without a manifest for uninstall --skills to sweep',
      );
    });

    test('only Kimi Code installs project skills at the git root', () {
      expect(
        AgentRegistry.agents
            .where((a) => a.projectInstallAtGitRoot)
            .map((a) => a.id),
        ['kimi'],
        reason: 'Kimi Code reads project skills from the repository root; '
            'the other agents read them from the folder they run in',
      );
    });

    test('agents list is not empty', () {
      expect(AgentRegistry.agents, isNotEmpty);
    });

    test('all agents have unique ids', () {
      final ids = AgentRegistry.agents.map((a) => a.id).toSet();
      expect(ids.length, AgentRegistry.agents.length);
    });

    test('findById returns correct agent', () {
      final claude = AgentRegistry.findById('claude');
      expect(claude, isNotNull);
      expect(claude!.displayName, 'Claude Code');
      expect(claude.binary, 'claude');
    });

    test('findById returns null for unknown id', () {
      expect(AgentRegistry.findById('nonexistent'), isNull);
    });

    test('executableAgents only includes canExecute: true agents', () {
      final executable = AgentRegistry.executableAgents;
      expect(executable, isNotEmpty);
      for (final agent in executable) {
        expect(agent.canExecute, isTrue,
            reason: '${agent.id} should be executable');
      }
    });

    test('executableAgents includes claude, cursor, gemini', () {
      final ids = AgentRegistry.executableAgents.map((a) => a.id).toSet();
      expect(ids, containsAll(['claude', 'cursor', 'gemini']));
    });

    test('executableAgents includes new CLI agents', () {
      final ids = AgentRegistry.executableAgents.map((a) => a.id).toSet();
      expect(ids, containsAll(['codex', 'aider', 'cline']));
    });

    test('IDE-only agents are not executable', () {
      for (final id in ['copilot', 'windsurf', 'roo', 'kilocode', 'amazonq']) {
        final agent = AgentRegistry.findById(id);
        expect(agent, isNotNull, reason: '$id should exist');
        expect(agent!.canExecute, isFalse,
            reason: '$id should not be executable');
      }
    });

    test('installableAgents returns all agents', () {
      expect(
          AgentRegistry.installableAgents.length, AgentRegistry.agents.length);
    });

    test('ideAgents only includes non-executable agents', () {
      final ide = AgentRegistry.ideAgents;
      expect(ide, isNotEmpty);
      for (final agent in ide) {
        expect(agent.canExecute, isFalse,
            reason: '${agent.id} should not be executable');
      }
      final ids = ide.map((a) => a.id).toSet();
      expect(ids, containsAll(['copilot', 'windsurf', 'roo']));
      expect(ids, isNot(contains('claude')));
    });

    test('executableAgents and ideAgents partition the full registry', () {
      expect(
        AgentRegistry.executableAgents.length + AgentRegistry.ideAgents.length,
        AgentRegistry.agents.length,
      );
    });

    test('all executable agents have a binary', () {
      for (final agent in AgentRegistry.executableAgents) {
        expect(agent.binary, isNotNull,
            reason: '${agent.id} should have a binary');
      }
    });

    test('executable non-skillDir agents declare an executionRulesPath', () {
      // Without it AgentInstaller writes no per-rule reference files and
      // `somnio run` fails on its first step — only skillDir agents get their
      // references/ directory from the install format itself.
      for (final agent in AgentRegistry.executableAgents) {
        if (agent.installFormat == InstallFormat.skillDir) continue;
        expect(agent.executionRulesPath, isNotNull,
            reason: '${agent.id} needs an executionRulesPath to be runnable');
      }
    });

    test('claude has correct configuration', () {
      final claude = AgentRegistry.findById('claude')!;
      expect(claude.promptStyle, PromptStyle.flag);
      expect(claude.promptFlag, '-p');
      expect(claude.installFormat, InstallFormat.skillDir);
      expect(claude.ruleExtension, '.md');
      expect(claude.tokenUsageParser, isNotNull);
      expect(claude.models, contains('haiku'));
    });

    test('claude installs skill directories under \$CLAUDE_CONFIG_DIR/skills',
        () {
      final claude = AgentRegistry.findById('claude')!;
      expect(
        claude.resolvedInstallPath(home: '/h', environment: const {}),
        '/h/.claude/skills',
      );
      expect(
        claude.resolvedInstallPath(
          home: '/h',
          environment: const {'CLAUDE_CONFIG_DIR': '/h/.claude-work'},
        ),
        '/h/.claude-work/skills',
      );
      expect(
        claude.resolvedScopedInstallPath(
          scope: InstallScope.project,
          home: '/h',
          projectRoot: '/repo',
          environment: const {'CLAUDE_CONFIG_DIR': '/h/.claude-work'},
        ),
        '/repo/.claude/skills',
      );
      expect(
        claude.resolvedGlobalInstallPaths(
          home: '/h',
          environment: const {'CLAUDE_CONFIG_DIR': '/h/.claude-work'},
        ),
        ['/h/.claude-work/skills'],
      );
    });

    test('cursor has correct configuration', () {
      final cursor = AgentRegistry.findById('cursor')!;
      expect(cursor.promptStyle, PromptStyle.positionalLast);
      expect(cursor.binary, 'agent');
      expect(cursor.installFormat, InstallFormat.singleFile);
      expect(cursor.executionRulesPath, isNotNull);
    });

    test('gemini has correct configuration', () {
      final gemini = AgentRegistry.findById('gemini')!;
      expect(gemini.promptStyle, PromptStyle.flag);
      expect(gemini.promptFlag, '-p');
      expect(gemini.installFormat, InstallFormat.skillDir);
      expect(gemini.tokenUsageParser, isNotNull);
    });

    test('antigravity installs skill directories, not workflows', () {
      // Antigravity IDE workflows stop working on 2026-10-19; skills live in
      // `~/.gemini/config/skills/<name>/SKILL.md`.
      final antigravity = AgentRegistry.findById('antigravity')!;
      expect(antigravity.canExecute, false);
      expect(antigravity.installFormat, InstallFormat.skillDir);
      expect(antigravity.executionRulesPath, isNull);
      expect(antigravity.ruleExtension, '.md');
      expect(antigravity.readInstructionTemplate, isNull);
      expect(
        antigravity.resolvedInstallPath(home: '/h'),
        '/h/.gemini/config/skills',
      );
    });

    test('antigravity records the workflow layout it replaced', () {
      final antigravity = AgentRegistry.findById('antigravity')!;
      expect(antigravity.legacyInstallFormat, InstallFormat.workflow);
      expect(
        antigravity.resolvedScopedLegacyInstallPath(
          scope: InstallScope.global,
          home: '/h',
          projectRoot: '/p',
        ),
        '/h/.gemini/antigravity',
      );
      expect(
        antigravity.resolvedExecutionRulesPath(home: '/h'),
        '/h/.gemini/antigravity/somnio_rules',
      );
    });

    group('opencode', () {
      final opencode = AgentRegistry.findById('opencode')!;

      test('installs into ~/.config/opencode/skills by default', () {
        expect(
          opencode.resolvedInstallPath(home: '/h', environment: const {}),
          '/h/.config/opencode/skills',
        );
      });

      test('follows \$XDG_CONFIG_HOME for the global scope', () {
        expect(
          opencode.resolvedInstallPath(
            home: '/h',
            environment: const {'XDG_CONFIG_HOME': '/xdg'},
          ),
          '/xdg/opencode/skills',
        );
      });

      test('also cleans the default folder while the variable relocates it',
          () {
        expect(
          opencode.resolvedGlobalInstallPaths(
            home: '/h',
            environment: const {'XDG_CONFIG_HOME': '/xdg'},
          ),
          ['/xdg/opencode/skills', '/h/.config/opencode/skills'],
        );
        expect(
          opencode.resolvedProtectedInstallPaths(
            home: '/h',
            environment: const {'XDG_CONFIG_HOME': '/xdg'},
          ),
          isEmpty,
        );
      });

      test('uses a relative \$XDG_CONFIG_HOME as typed', () {
        expect(
          opencode.resolvedInstallPath(
            home: '/h',
            environment: const {'XDG_CONFIG_HOME': 'cfg'},
          ),
          'cfg/opencode/skills',
        );
      });

      test('ignores a blank \$XDG_CONFIG_HOME', () {
        expect(
          opencode.resolvedInstallPath(
            home: '/h',
            environment: const {'XDG_CONFIG_HOME': '  '},
          ),
          '/h/.config/opencode/skills',
        );
      });

      test('keeps project installs in .opencode/skills', () {
        expect(
          opencode.resolvedScopedInstallPath(
            scope: InstallScope.project,
            home: '/h',
            projectRoot: '/repo',
            environment: const {'XDG_CONFIG_HOME': '/xdg'},
          ),
          '/repo/.opencode/skills',
        );
      });

      test('records ~/.opencode/skills as its legacy folder', () {
        expect(
          opencode.resolvedScopedLegacyInstallPath(
            scope: InstallScope.global,
            home: '/h',
            projectRoot: '/repo',
          ),
          '/h/.opencode/skills',
        );
        expect(
          opencode.resolvedExecutionRulesPath(
            home: '/h',
            environment: const {'XDG_CONFIG_HOME': '/xdg'},
          ),
          '/h/.opencode/somnio_rules',
        );
      });
    });

    test('codex has correct configuration', () {
      final codex = AgentRegistry.findById('codex')!;
      expect(codex.promptStyle, PromptStyle.subcommand);
      expect(codex.promptFlag, 'exec');
      expect(codex.autoApproveFlags,
          ['--dangerously-bypass-approvals-and-sandbox']);
      expect(codex.outputFlags, ['--json']);
      expect(codex.models, contains('gpt-5.3-codex'));
    });

    test('codex installs skill directories under \$CODEX_HOME/skills', () {
      final codex = AgentRegistry.findById('codex')!;
      expect(codex.installFormat, InstallFormat.skillDir);
      expect(codex.executionRulesPath, isNull);
      expect(
        codex.resolvedInstallPath(home: '/h', environment: const {}),
        '/h/.codex/skills',
      );
      expect(
        codex.resolvedInstallPath(
          home: '/h',
          environment: const {'CODEX_HOME': '/custom/codex'},
        ),
        '/custom/codex/skills',
      );
    });

    test('kimi runs a single prompt with kimi -p', () {
      final kimi = AgentRegistry.findById('kimi')!;
      expect(kimi.displayName, 'Kimi Code');
      expect(kimi.canExecute, isTrue);
      expect(kimi.binary, 'kimi');
      // `-p` already applies the auto permission policy and rejects `--yolo`.
      expect(kimi.buildArgs('prompt'), ['-p', 'prompt']);
    });

    test('kimi installs skill directories under \$KIMI_CODE_HOME/skills', () {
      final kimi = AgentRegistry.findById('kimi')!;
      expect(kimi.installFormat, InstallFormat.skillDir);
      expect(kimi.executionRulesPath, isNull);
      expect(kimi.legacyInstallFormat, isNull);
      expect(kimi.resolvedInstallPath(home: '/h'), '/h/.kimi-code/skills');
      expect(
        kimi.resolvedInstallPath(
          home: '/h',
          environment: const {'KIMI_CODE_HOME': '/h/.config/kimi-code'},
        ),
        '/h/.config/kimi-code/skills',
      );
      expect(
        kimi.resolvedScopedInstallPath(
          scope: InstallScope.project,
          home: '/h',
          projectRoot: '/repo',
          environment: const {'KIMI_CODE_HOME': '/h/.config/kimi-code'},
        ),
        '/repo/.kimi-code/skills',
      );
    });

    test('kimi leaves ~/.kimi-code alone while KIMI_CODE_HOME relocates it',
        () {
      // No earlier release installed there, and it may be another profile.
      final kimi = AgentRegistry.findById('kimi')!;
      expect(
        kimi.resolvedGlobalInstallPaths(
          home: '/h',
          environment: const {'KIMI_CODE_HOME': '/h/.config/kimi-code'},
        ),
        ['/h/.config/kimi-code/skills'],
      );
    });

    test('agents that load <name>/SKILL.md install skill directories', () {
      // Each of these only loads `<name>/SKILL.md` directories from its
      // install path, so the flat markdown files earlier releases wrote there
      // were never picked up. The old layout stays recorded for migration.
      for (final id in [
        'codex',
        'gemini',
        'auggie',
        'opencode',
        'cline',
        'codebuddy',
        'qwen',
      ]) {
        final agent = AgentRegistry.findById(id)!;
        expect(agent.installFormat, InstallFormat.skillDir, reason: id);
        expect(agent.executionRulesPath, isNull, reason: id);
        expect(agent.legacyInstallFormat, InstallFormat.markdown, reason: id);
        expect(
          agent.legacyExecutionRulesPath,
          endsWith('/somnio_rules'),
          reason: id,
        );
      }
    });

    test('agents moved to the folder they read record the old one', () {
      // Each was installed to a folder the agent never reads, or (Roo, Kilo)
      // to a rules folder it adds to every request; the old folder stays
      // recorded so update migrates it and remove/uninstall clean it.
      // A null project path means project installs go global.
      const expected =
          <String, ({String global, String? project, String legacy})>{
        'windsurf': (
          global: '/h/.codeium/windsurf/skills',
          project: '/p/.windsurf/skills',
          legacy: '/h/.windsurf/workflows',
        ),
        'amp': (
          global: '/h/.config/amp/skills',
          project: null,
          legacy: '/h/.amp/skills',
        ),
        'copilot': (
          global: '/h/.copilot/skills',
          project: '/p/.github/skills',
          legacy: '/h/.copilot/agents',
        ),
        'roo': (
          global: '/h/.roo/skills',
          project: '/p/.roo/skills',
          legacy: '/h/.roo/rules',
        ),
        'kilocode': (
          global: '/h/.kilocode/skills',
          project: '/p/.kilocode/skills',
          legacy: '/h/.kilocode/rules',
        ),
      };
      for (final MapEntry(key: id, value: paths) in expected.entries) {
        final agent = AgentRegistry.findById(id)!;
        expect(agent.installFormat, InstallFormat.skillDir, reason: id);
        expect(agent.legacyInstallFormat, InstallFormat.markdown, reason: id);
        expect(agent.executionRulesPath, isNull, reason: id);
        expect(agent.resolvedInstallPath(home: '/h'), paths.global, reason: id);
        expect(
          agent.supportsProjectScope,
          paths.project != null,
          reason: id,
        );
        if (paths.project case final project?) {
          expect(
            agent.resolvedScopedInstallPath(
              scope: InstallScope.project,
              home: '/h',
              projectRoot: '/p',
            ),
            project,
            reason: id,
          );
        }
        expect(
          agent.resolvedScopedLegacyInstallPath(
            scope: InstallScope.global,
            home: '/h',
            projectRoot: '/p',
          ),
          paths.legacy,
          reason: id,
        );
      }
      expect(
        AgentRegistry.findById('amp')!.resolvedExecutionRulesPath(home: '/h'),
        '/h/.amp/somnio_rules',
      );
    });

    for (final (id, legacy) in [
      ('roo', '/p/.roo/rules'),
      ('kilocode', '/p/.kilocode/rules'),
    ]) {
      test('$id records its old project rules folder', () {
        expect(
          AgentRegistry.findById(id)!.resolvedScopedLegacyInstallPath(
            scope: InstallScope.project,
            home: '/h',
            projectRoot: '/p',
          ),
          legacy,
        );
      });
    }

    test('amazonq installs prompts where the Q CLI reads them', () {
      final amazonq = AgentRegistry.findById('amazonq')!;
      expect(amazonq.installFormat, InstallFormat.markdown);
      expect(
        amazonq.resolvedInstallPath(home: '/h'),
        '/h/.aws/amazonq/prompts',
      );
      // The project folder did not move, so it is its own legacy folder.
      expect(
        amazonq.resolvedProjectInstallPaths(projectRoot: '/p', home: '/h'),
        ['/p/.amazonq/prompts'],
      );
      expect(
        amazonq.resolvedScopedLegacyInstallPath(
          scope: InstallScope.global,
          home: '/h',
          projectRoot: '/p',
        ),
        '/h/.amazonq/prompts',
      );
    });

    test('no agent installs into the skills.sh store at global scope', () {
      for (final agent in AgentRegistry.agents) {
        for (final dir in [
          ...agent.resolvedGlobalInstallPaths(home: '/h'),
          if (agent.resolvedScopedLegacyInstallPath(
            scope: InstallScope.global,
            home: '/h',
            projectRoot: '/p',
          )
              case final legacy?)
            legacy,
        ]) {
          expect(dir, isNot('/h/.agents/skills'), reason: agent.id);
        }
      }
    });

    test('all CLI agents with yolo-style auto-approve', () {
      // Agents that have auto-approve/yolo flags
      final expectations = {
        'claude': ['--allowedTools', 'Read,Bash,Glob,Grep,Write'],
        'cursor': ['--print', '--force'],
        'gemini': ['--yolo'],
        'codex': ['--dangerously-bypass-approvals-and-sandbox'],
        'auggie': ['--print'],
        'aider': ['--yes-always'],
        'cline': ['-y'],
        'codebuddy': ['--dangerously-skip-permissions'],
        'qwen': ['--yolo'],
      };
      for (final entry in expectations.entries) {
        final agent = AgentRegistry.findById(entry.key)!;
        expect(agent.autoApproveFlags, entry.value,
            reason: '${entry.key} autoApproveFlags');
      }
    });

    test('agents without auto-approve have empty flags', () {
      for (final id in ['amp', 'opencode', 'kimi']) {
        final agent = AgentRegistry.findById(id)!;
        expect(agent.autoApproveFlags, isEmpty,
            reason: '$id should have no autoApproveFlags');
      }
    });

    test('agents with output flags are correctly configured', () {
      final expectations = {
        'claude': ['--output-format', 'json'],
        'cursor': ['--output-format', 'json'],
        'gemini': ['-o', 'json'],
        'codex': ['--json'],
        'auggie': ['--output-format', 'json'],
        'amp': ['--stream-json'],
        'cline': ['--json'],
        'opencode': ['-f', 'json'],
        'codebuddy': ['--output-format', 'json'],
        'qwen': ['--output-format', 'json'],
      };
      for (final entry in expectations.entries) {
        final agent = AgentRegistry.findById(entry.key)!;
        expect(agent.outputFlags, entry.value,
            reason: '${entry.key} outputFlags');
      }
    });
  });

  group('modelTiers', () {
    final expected = {
      'claude': {'cheap': 'haiku', 'mid': 'sonnet', 'frontier': 'opus'},
      'cursor': {
        'cheap': 'claude-4.5-haiku',
        'mid': 'claude-4.6-sonnet',
        'frontier': 'claude-4.6-opus',
      },
      'gemini': {
        'cheap': 'gemini-3-flash',
        'mid': 'gemini-2.5-pro',
        'frontier': 'gemini-3-pro',
      },
      'codex': {
        'cheap': 'gpt-5.1-codex-mini',
        'mid': 'gpt-5.2-codex',
        'frontier': 'gpt-5.3-codex',
      },
      'auggie': {
        'cheap': 'claude-haiku-4-5',
        'mid': 'claude-sonnet-4-5',
        'frontier': 'claude-opus-4-6',
      },
      'qwen': {
        'cheap': 'qwen3-coder-next',
        'mid': 'qwen3-coder-plus',
        'frontier': 'qwen3-5-plus',
      },
    };

    test('populated agents have the exact three-tier map', () {
      for (final entry in expected.entries) {
        final agent = AgentRegistry.findById(entry.key)!;
        expect(agent.modelTiers, entry.value, reason: entry.key);
      }
    });

    test('every tier model ID exists in the agent models list', () {
      for (final id in expected.keys) {
        final agent = AgentRegistry.findById(id)!;
        for (final model in agent.modelTiers.values) {
          expect(agent.models, contains(model),
              reason: '$id tier model $model must be in models');
        }
      }
    });

    test('resolveTier on populated agents returns mapped IDs', () {
      final claude = AgentRegistry.findById('claude')!;
      expect(claude.resolveTier('cheap'), 'haiku');
      expect(claude.resolveTier('frontier'), 'opus');
    });

    test('agents without a clean three-tier split have an empty map', () {
      for (final id in [
        'amp',
        'aider',
        'cline',
        'opencode',
        'codebuddy',
        'kimi',
        'antigravity',
        'copilot',
        'windsurf',
        'roo',
        'kilocode',
        'amazonq',
      ]) {
        final agent = AgentRegistry.findById(id)!;
        expect(agent.modelTiers, isEmpty, reason: id);
      }
    });

    test('executable agents with no models resolve every tier to null', () {
      // No modelTiers, defaultModel, or fallbackModel to resolve against, so
      // the tier must not leak to the CLI as `--model cheap`.
      for (final id in [
        'amp',
        'aider',
        'cline',
        'opencode',
        'codebuddy',
        'kimi',
      ]) {
        final agent = AgentRegistry.findById(id)!;
        for (final tier in ['cheap', 'mid', 'frontier']) {
          expect(agent.resolveTier(tier), isNull, reason: '$id $tier');
        }
      }
    });

    test('an unresolved tier emits no model flag', () {
      final amp = AgentRegistry.findById('amp')!;
      final args = amp.buildArgs('prompt', model: amp.resolveTier('cheap'));
      expect(args, isNot(contains(amp.modelFlag)));
      expect(args, isNot(contains('cheap')));
    });
  });
}
