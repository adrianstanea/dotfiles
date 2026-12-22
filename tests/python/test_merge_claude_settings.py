import pytest

from scripts.python.merge_claude_settings import merge_settings


def test_merge_preserves_user_choices_and_is_idempotent():
    original = {
        "model": "custom-model",
        "enabledPlugins": {"disabled@adrianstanea": False},
        "env": {"CLAUDE_CODE_SUBAGENT_MODEL": "custom-subagent"},
        "permissions": {
            "allow": ["Bash(custom *)"],
            "ask": ["custom-action"],
        },
    }
    options = {
        "repository": "owner/agents",
        "plugins": ["disabled", "enabled"],
        "official_plugins": ["official-plugin"],
    }

    first = merge_settings(original, **options)
    second = merge_settings(first, **options)

    assert first == second
    assert second["model"] == "custom-model"
    assert second["enabledPlugins"]["disabled@adrianstanea"] is False
    assert second["enabledPlugins"]["enabled@adrianstanea"] is True
    assert second["enabledPlugins"]["official-plugin@claude-plugins-official"] is True
    assert second["env"]["CLAUDE_CODE_SUBAGENT_MODEL"] == "custom-subagent"
    assert "Bash(custom *)" in second["permissions"]["allow"]
    assert "custom-action" in second["permissions"]["ask"]
    assert "Bash(git push *)" in second["permissions"]["ask"]
    assert second["extraKnownMarketplaces"]["adrianstanea"]["source"]["repo"] == (
        "owner/agents"
    )


@pytest.mark.parametrize("settings", [None, [], "invalid"])
def test_merge_rejects_non_object_settings(settings):
    with pytest.raises(ValueError, match="JSON object"):
        merge_settings(
            settings,
            repository="owner/agents",
            plugins=[],
            official_plugins=[],
        )
