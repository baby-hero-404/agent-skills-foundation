from click.testing import CliRunner

from tasklist import cli


def test_add_and_list(tmp_path, monkeypatch):
    monkeypatch.setattr(cli, "TASK_FILE", tmp_path / "tasks.json")
    runner = CliRunner()
    assert runner.invoke(cli.main, ["add", "write docs"]).exit_code == 0
    result = runner.invoke(cli.main, ["list"])
    assert "[ ] 1 write docs" in result.output
