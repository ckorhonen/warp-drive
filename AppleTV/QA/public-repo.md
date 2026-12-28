# Public repository evidence

## Scope

This receipt covers the public-repository hygiene change for `ckorhonen/warp-drive`.
It adds the MIT license, private vulnerability reporting guidance, a short README
pointer to both documents, and this evidence file. No AppleTV source was changed.

## Local checks

- Repository was clean on `main` before these files were edited.
- `README.md` already linked the public release downloads and described the
  notarized Developer ID release.
- `./build.sh` was not rerun because this change only adds documentation and
  repository policy files. Existing CI/build instructions remain unchanged.

## Remote checks

- The scoped commit is `d8a720e32b7e2f4ba02608b5333e0a74f41c1abb`.
- `origin/main` read back to the same SHA after push. The working tree is clean.
- GitHub repository metadata read back `visibility: public`, default branch
  `main`, and admin permission for the connected account.
- `GET /repos/ckorhonen/warp-drive/private-vulnerability-reporting` returned
  `{ "enabled": false }`, so private vulnerability reporting is currently off.
- The endpoint is supported, but the available local GitHub CLI/API credential
  was rejected. The authorized enable attempt returned HTTP 401
  `Requires authentication`. The connected GitHub app exposes no write method
  for this repository setting. No claim is made that the setting was enabled.
