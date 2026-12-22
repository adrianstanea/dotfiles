import json

import pytest

from scripts.python.merge_vscode_settings import merge_file, merge_settings


def test_merge_preserves_custom_settings_and_is_idempotent():
    original = {
        "editor.fontSize": 15,
        "chat.defaultConfiguration": {"mode": "agent"},
        "chat.tools.terminal.autoApprove": {"Bash(ls *)": True},
    }

    first = merge_settings(original)
    second = merge_settings(first)

    assert first == second
    assert second["editor.fontSize"] == 15
    assert second["chat.defaultConfiguration"] == {
        "mode": "agent",
        "approvals": "manual",
    }
    assert second["chat.tools.terminal.autoApprove"]["Bash(ls *)"] is True
    assert second["chat.tools.terminal.autoApprove"][
        r"/(^|\s)(?:[^\s]*/)?gh(?=\s|$)/"
    ] == {"approve": False, "matchCommandLine": True}
    assert second["githubPullRequests.codingAgent.enabled"] is False


@pytest.mark.parametrize(
    "settings",
    [
        [],
        {"chat.defaultConfiguration": []},
        {"chat.tools.terminal.autoApprove": []},
    ],
)
def test_merge_rejects_invalid_shapes(settings):
    with pytest.raises(ValueError):
        merge_settings(settings)


def test_merge_file_creates_missing_file_and_rejects_bad_json(tmp_path):
    settings_path = tmp_path / "nested" / "settings.json"
    merge_file(settings_path)
    created = json.loads(settings_path.read_text())
    assert created["chat.defaultConfiguration"]["approvals"] == "manual"

    bad_path = tmp_path / "invalid.json"
    bad_path.write_text("[]")
    with pytest.raises(ValueError):
        merge_file(bad_path)
    assert bad_path.read_text() == "[]"
