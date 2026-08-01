# Architecture

## Components

```text
Windows or Linux host
        |
        | 127.0.0.1:3128
        v
Squid proxy (10.77.0.10) ---- HTTP ----> demo endpoint (10.77.0.20)
        ^
        |
test client (10.77.0.30)
```

Docker creates the isolated `10.77.0.0/24` bridge. Only the proxy port is published, and it is bound to host loopback. The endpoint and client have no published ports.

The nftables configuration is a separate Linux-host example. It is not applied by Docker Compose and must be explicitly validated and installed on a dedicated lab host.

## Proxy policy

Squid permits requests only from localhost and the lab subnet. Unsafe destination ports, invalid CONNECT requests, and every source outside the allowlist are denied. Caching is disabled so the demonstration does not retain response bodies.

## Firewall policy

Input and forwarding use default-drop policies. Established traffic is accepted, and only explicitly documented lab traffic is allowed. The project does not flush the machine's complete ruleset.

## Optional directory authentication

The LDAP example is disabled by default. It uses `lab.example.test` and reads the bind password from `/run/secrets/ldap_bind_password`. A real deployment must use encrypted LDAP, certificate validation, least-privilege bind credentials, and a private secret manager.
