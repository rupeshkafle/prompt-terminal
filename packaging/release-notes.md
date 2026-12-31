Prompt Linux artifacts are produced from the tagged commit.

Available artifacts:

- `prompt-terminal-<version>-1.<dist>.x86_64.rpm`
- `prompt-terminal_<version>_amd64.deb`
- `prompt-<version>-x86_64.AppImage`
- `SHA256SUMS`
- `*.sig` Sigstore bundle signatures

Verification:

```sh
sha256sum -c SHA256SUMS
cosign verify-blob \
  --bundle prompt-<version>-x86_64.AppImage.sig \
  --certificate-identity-regexp 'https://github.com/rupeshkafle/prompt-terminal/.*' \
  --certificate-oidc-issuer 'https://token.actions.githubusercontent.com' \
  prompt-<version>-x86_64.AppImage
```

Build provenance is also attached through GitHub Artifact Attestations.
