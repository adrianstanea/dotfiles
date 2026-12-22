"""Merge managed marketplace, plugin, and publication-safety settings."""

from typing import Any


def merge_settings(
    settings: object,
    *,
    repository: str,
    plugins: list[str],
    official_plugins: list[str],
) -> dict[str, Any]:
    """Apply managed Claude settings without discarding user customizations."""
    if not isinstance(settings, dict):
        raise ValueError("Claude settings must be a JSON object")

    settings.setdefault("extraKnownMarketplaces", {})["adrianstanea"] = {
        "source": {"source": "github", "repo": repository}
    }

    enabled = settings.setdefault("enabledPlugins", {})
    for plugin in plugins:
        enabled.setdefault(f"{plugin}@adrianstanea", True)
    for plugin in official_plugins:
        enabled.setdefault(f"{plugin}@claude-plugins-official", True)

    settings.setdefault("env", {}).setdefault("CLAUDE_CODE_SUBAGENT_MODEL", "sonnet")

    allow = [
        "Bash(git status *)",
        "Bash(git diff *)",
        "Bash(git log *)",
        "Bash(git show *)",
    ]
    ask = [
        "Bash(git push *)",
        "Bash(git push)",
        *(f"Bash(gh {verb} *)" for verb in (
            "pr create", "pr ready", "pr merge", "pr edit", "pr comment", "pr review", "pr close",
            "pr reopen", "release create", "issue create", "issue comment",
            "stack push", "stack submit", "stack sync", "stack merge",
        )),
        *(f"Bash(gh {verb})" for verb in (
            "pr create", "pr ready", "pr merge", "pr edit", "pr comment", "pr review", "pr close",
            "pr reopen", "release create", "issue create", "issue comment",
        )),
        "Bash(gh api -X *)",
        "Bash(gh api --method *)",
        "Bash(gh api --method=*)",
        "Bash(gh api graphql *)",
        "mcp__github__create_pull_request",
        "mcp__github__update_pull_request",
        "mcp__github__merge_pull_request",
        "mcp__github__create_pull_request_review",
        "mcp__github__add_issue_comment",
        "mcp__github__create_issue",
        "mcp__github__push_files",
        "mcp__github__create_or_update_file",
    ]
    permissions = settings.setdefault("permissions", {})
    for key, managed in (("allow", allow), ("ask", ask)):
        rules = permissions.setdefault(key, [])
        rules.extend(rule for rule in managed if rule not in rules)

    return settings
