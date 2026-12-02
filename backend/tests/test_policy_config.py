"""Smoke tests for policy/config.yaml.

These guard the shape and the key values of the policy file until the
Pydantic PolicyConfig model replaces them in Phase 3.
"""

from decimal import Decimal
from pathlib import Path
from typing import Any
from zoneinfo import ZoneInfo

import yaml

CONFIG_PATH = Path(__file__).resolve().parents[1] / "app" / "policy" / "config.yaml"


def load_config() -> dict[str, Any]:
    with CONFIG_PATH.open() as f:
        data: dict[str, Any] = yaml.safe_load(f)
    return data


def test_store_timezone_is_valid() -> None:
    config = load_config()
    ZoneInfo(config["store"]["timezone"])


def test_money_values_are_decimal_strings() -> None:
    config = load_config()
    money_values = [
        config["refunds"]["auto_approve_limit"],
        config["damaged_or_wrong_item"]["no_return_below"],
        config["agent_limits"]["max_cost_usd_per_run"],
    ]
    for value in money_values:
        assert isinstance(value, str), f"{value!r} must be a quoted string, not a float"
        Decimal(value)


def test_phase_0_defaults() -> None:
    config = load_config()
    assert config["returns"]["window_days"] == 30
    assert config["returns"]["window_inclusive"] is True
    assert Decimal(config["refunds"]["auto_approve_limit"]) == Decimal("100.00")
    assert config["refunds"]["limit_scope"] == "cumulative_per_order"
    assert config["lost_package"]["no_scan_days"] == 7
    assert config["delivered_not_received"]["action"] == "escalate"
    assert config["reships"]["max_per_order"] == 1
