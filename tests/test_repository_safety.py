from __future__ import annotations

import ipaddress
import re
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
TEXT_SUFFIXES = {
    ".cff",
    ".conf",
    ".dat",
    ".example",
    ".json",
    ".md",
    ".nft",
    ".ps1",
    ".py",
    ".sh",
    ".txt",
    ".yaml",
    ".yml",
}
TEXT_NAMES = {"Dockerfile", "LICENSE", "NOTICE", ".gitignore", ".gitattributes"}
BLOCKED_SUFFIXES = {
    ".cer",
    ".crt",
    ".der",
    ".iso",
    ".key",
    ".kdbx",
    ".ova",
    ".ovf",
    ".p12",
    ".pem",
    ".pfx",
    ".sav",
    ".vbox",
    ".vdi",
    ".vhd",
    ".vhdx",
    ".vmdk",
}
ALLOWED_LAB_NETWORK = ipaddress.ip_network("10.77.0.0/24")


def repository_files() -> list[Path]:
    return [path for path in ROOT.rglob("*") if path.is_file() and ".git" not in path.parts]


def text_files() -> list[Path]:
    return [
        path
        for path in repository_files()
        if path.suffix.lower() in TEXT_SUFFIXES or path.name in TEXT_NAMES
    ]


class RepositorySafetyTests(unittest.TestCase):
    def test_required_open_source_files_exist(self) -> None:
        for name in (
            "README.md",
            "LICENSE",
            "NOTICE",
            "SECURITY.md",
            "CONTRIBUTING.md",
            "CODE_OF_CONDUCT.md",
        ):
            self.assertTrue((ROOT / name).is_file(), f"missing {name}")

    def test_no_blocked_artifact_types(self) -> None:
        blocked = [path.relative_to(ROOT) for path in repository_files() if path.suffix.lower() in BLOCKED_SUFFIXES]
        self.assertEqual([], blocked)

    def test_no_oversized_files(self) -> None:
        oversized = [path.relative_to(ROOT) for path in repository_files() if path.stat().st_size > 1024 * 1024]
        self.assertEqual([], oversized)

    def test_no_common_secret_formats(self) -> None:
        patterns = {
            "private key": re.compile(r"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----"),
            "GitHub classic token": re.compile(r"\bghp_[A-Za-z0-9]{30,}\b"),
            "GitHub fine-grained token": re.compile(r"\bgithub_pat_[A-Za-z0-9_]{30,}\b"),
            "AWS access key": re.compile(r"\bAKIA[0-9A-Z]{16}\b"),
        }
        findings: list[str] = []
        for path in text_files():
            content = path.read_text(encoding="utf-8", errors="strict")
            for label, pattern in patterns.items():
                if pattern.search(content):
                    findings.append(f"{label}: {path.relative_to(ROOT)}")
        self.assertEqual([], findings)

    def test_private_addresses_are_limited_to_lab_subnet(self) -> None:
        pattern = re.compile(
            r"(?<![0-9])(?:10\.(?:[0-9]{1,3}\.){2}[0-9]{1,3}|"
            r"192\.168\.(?:[0-9]{1,3}\.)[0-9]{1,3}|"
            r"172\.(?:1[6-9]|2[0-9]|3[01])\.(?:[0-9]{1,3}\.)[0-9]{1,3})(?![0-9])"
        )
        findings: list[str] = []
        for path in text_files():
            content = path.read_text(encoding="utf-8", errors="strict")
            for raw_address in pattern.findall(content):
                address = ipaddress.ip_address(raw_address)
                if address not in ALLOWED_LAB_NETWORK:
                    findings.append(f"{address}: {path.relative_to(ROOT)}")
        self.assertEqual([], findings)

    def test_configuration_uses_reserved_test_domain(self) -> None:
        configuration = "\n".join(
            path.read_text(encoding="utf-8")
            for path in (ROOT / "config").rglob("*")
            if path.is_file()
        )
        self.assertIn("lab.example.test", configuration)
        self.assertNotRegex(configuration, r"(?i)\b(?:[a-z0-9-]+\.)+(?:internal|intra|lan|local)\b")

    def test_proxy_is_deny_by_default(self) -> None:
        squid = (ROOT / "config/squid/squid.conf").read_text(encoding="utf-8")
        self.assertRegex(squid, r"(?m)^http_access allow labnet$")
        self.assertRegex(squid, r"(?m)^http_access deny all$")
        self.assertLess(squid.index("http_access allow labnet"), squid.index("http_access deny all"))

    def test_firewall_is_deny_by_default(self) -> None:
        firewall = (ROOT / "config/nftables/lab-firewall.nft").read_text(encoding="utf-8")
        self.assertGreaterEqual(firewall.count("policy drop;"), 2)
        self.assertNotIn("flush ruleset", firewall)


if __name__ == "__main__":
    unittest.main()
