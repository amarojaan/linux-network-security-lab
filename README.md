# Linux Network Security Lab

A safe, reproducible lab for studying a forward HTTP proxy and a host firewall on Linux.

This repository is a clean-room modernization of networking work first carried out by the maintainer in 2014. It contains no production configuration, institutional identifiers, real credentials, private documents, or virtual-machine images from the original environment.

## What is included

- A locked-down Squid forward proxy for the isolated `10.77.0.0/24` lab network.
- A modern `nftables` ruleset with explicit input, forwarding, and NAT policies.
- A WPAD example using the reserved `lab.example.test` domain.
- An optional LDAP authentication example that reads its password from a secret file.
- A Docker Compose demonstration that exposes the proxy only on `127.0.0.1`.
- Automated tests that reject common credentials, private keys, unexpected private networks, oversized files, and unsafe artifacts.
- GitHub Actions checks for Python tests, ShellCheck, Squid parsing, nftables syntax, and Compose validation.

## Safety model

The lab deliberately uses:

- `lab.example.test`, a domain reserved for documentation and testing;
- `10.77.0.0/24`, an isolated private subnet used only by this lab;
- containers without access to host network mode;
- loopback-only publication of the proxy port;
- deny-by-default access control.

Do not replace these examples with production addresses or credentials in a public fork.

## Quick start

Requirements: Docker Desktop with Docker Compose.

```powershell
docker compose config
docker compose up --build -d proxy endpoint
docker compose --profile test run --rm client
docker compose down
```

The test client requests the demonstration endpoint through Squid. The proxy is available to the Windows host only at `127.0.0.1:3128`.

## Validate before publishing

On Windows PowerShell:

```powershell
./tools/prepublish-audit.ps1
python -m unittest discover -s tests -v
```

On Linux:

```bash
bash scripts/validate-config.sh
```

The audit is designed to fail closed. Review every finding instead of weakening the checks.

## Applying the firewall

The nftables rules are for a dedicated Linux lab host, not for Windows and not for a production server. Validation is harmless:

```bash
sudo nft --check --file config/nftables/lab-firewall.nft
```

Application is intentionally separate and requires explicit interface names:

```bash
sudo scripts/apply-firewall.sh --wan eth0 --lan eth1
```

The script modifies only the `lab_filter` and `lab_nat` tables owned by this project. It refuses to replace existing tables unless `--replace` is supplied.

## Project status

This is a newly reconstructed open-source project. Its historical inspiration does not imply that this GitHub repository existed in 2014, and the project makes no claim of current downstream adoption. See [Open-source readiness](docs/open-source-readiness.md) for the evidence that should be collected honestly as the project develops.

## Contributing and security

Please read [CONTRIBUTING.md](CONTRIBUTING.md) before proposing changes. Report security issues according to [SECURITY.md](SECURITY.md); do not open a public issue containing a secret or a real network configuration.

## License

Apache License 2.0. See [LICENSE](LICENSE).
