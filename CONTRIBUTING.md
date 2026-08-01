# Contributing

Contributions that improve safety, reproducibility, documentation, portability, or test coverage are welcome.

## Before opening a pull request

1. Open an issue for substantial behavioral changes.
2. Keep examples within `10.77.0.0/24` and `lab.example.test`.
3. Do not submit copied institutional, employer, classroom, or proprietary material.
4. Add or update tests for behavioral changes.
5. Run the pre-publication audit and unit tests.

```powershell
./tools/prepublish-audit.ps1
python -m unittest discover -s tests -v
```

On Linux, also run `bash scripts/validate-config.sh`.

## Commit and review expectations

- Make each commit explain one coherent change.
- Describe the reason for the change, not only the files touched.
- Respond to review with additional commits; maintainers may squash on merge.
- Automated or trivial changes created only to increase activity metrics will be closed.

All contributions are licensed under Apache-2.0.
