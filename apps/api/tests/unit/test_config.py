import pytest

from app.core.config import Environment, Settings


def test_cors_origins_accept_comma_separated_env(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setenv("CORS_ORIGINS", "https://a.example, https://b.example ,")
    settings = Settings(_env_file=None)
    assert settings.cors_origins == ["https://a.example", "https://b.example"]


@pytest.mark.parametrize(
    ("env", "production", "docs"),
    [
        (Environment.LOCAL, False, True),
        (Environment.STAGING, False, True),
        (Environment.PRODUCTION, True, False),
    ],
)
def test_environment_flags(env: Environment, production: bool, docs: bool) -> None:
    settings = Settings(app_env=env)
    assert settings.is_production is production
    assert settings.docs_enabled is docs
