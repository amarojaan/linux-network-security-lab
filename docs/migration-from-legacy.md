# Clean-room modernization notes

This repository preserves learning objectives, not operational data.

## Preserved concepts

- forward proxy access control;
- deny-by-default packet filtering;
- directory-backed authentication as an optional extension;
- automatic proxy discovery as a documented example;
- logging, validation, and maintainability.

## Deliberately excluded

- original scripts and reports;
- organization names, acronyms, topology, and internal domains;
- original address ranges and hostnames;
- credentials, hashes, certificates, logs, and user records;
- virtual-machine images and licensed operating systems;
- historical screenshots and administrative procedures.

## Technical changes

- `nftables` replaces legacy host firewall syntax.
- Container isolation replaces distribution-specific proxy installation steps for the quick demonstration.
- Safety tests prevent common confidential artifacts from entering the repository.
- Runtime secret files replace passwords embedded in configuration examples.
- CI validates every proposed change before it is merged.
