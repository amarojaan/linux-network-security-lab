# Open-source readiness and evidence

Repository quality and ecosystem adoption are different things. This project can automate quality checks; it cannot manufacture legitimate users, contributors, dependents, downloads, or project age.

## Evidence to maintain

- release notes tied to meaningful functionality;
- reproducible issue reports and their resolutions;
- external contributors and reviews, when they occur naturally;
- documented users or educational deployments with permission;
- package or image download statistics from public registries;
- dependency information from supported public ecosystems;
- current OpenSSF Criticality Score output using the default configuration.

## Practices to avoid

- empty or backdated commits;
- fake issues, contributors, stars, dependents, or downloads;
- automated contribution-graph padding;
- duplicate releases without functional changes;
- unsupported claims of production use or ecosystem importance.

## Measuring the score

After the repository is public, the official tool can be run with its default configuration:

```powershell
$env:GITHUB_AUTH_TOKEN = Read-Host "GitHub token" -AsSecureString |
    ForEach-Object { [System.Net.NetworkCredential]::new("", $_).Password }

& "$env:USERPROFILE\go\bin\criticality_score.exe" `
    -depsdev-disable `
    -format text `
    "https://github.com/amarojaan/linux-network-security-lab"

Remove-Item Env:GITHUB_AUTH_TOKEN -ErrorAction SilentlyContinue
```

Never commit the token or paste the resulting token into an issue.
