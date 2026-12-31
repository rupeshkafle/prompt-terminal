# Prompt release signing policy

Prompt releases use a transparent, reproducible-by-inspection model for a pre-1.0 prototype.

## Signing model

1. CI builds native artifacts from the tagged Git commit.
2. CI generates `SHA256SUMS` covering every published binary artifact.
3. Each artifact is signed with Sigstore cosign keyless signing.
   - OIDC issuer: `https://token.actions.githubusercontent.com`
   - Certificate identity: any workflow under `rupeshkafle/prompt-terminal`
4. GitHub build provenance is attached with `actions/attest-build-provenance`.
5. Release maintainers must verify at least one artifact with cosign before announcing a release.

## Artifacts

Every stable or pre-release tag must publish:

- Fedora/RHEL `.rpm`
- Debian/Ubuntu `.deb`
- `x86_64` AppImage
- `SHA256SUMS`
- one Sigstore bundle per binary artifact

## Verification

```sh
sha256sum -c SHA256SUMS
cosign verify-blob \
  --bundle <artifact>.sig \
  --certificate-identity-regexp 'https://github.com/rupeshkafle/prompt-terminal/.*' \
  --certificate-oidc-issuer 'https://token.actions.githubusercontent.com' \
  <artifact>
```

## Key policy

- No long-lived signing keys are required for the current prototype.
- Keyless Sigstore records the GitHub workflow identity that produced the artifact.
- If Prompt graduates beyond prototype, move to a maintainer-owned GPG key and publish the fingerprint in the repository and release notes.
- A maintainer GPG key may additionally sign `SHA256SUMS` with:
  ```sh
  gpg --armor --detach-sign SHA256SUMS
  ```
  If GPG signing is enabled, the public key fingerprint must be pinned in `RELEASE_KEY_FINGERPRINT`.

## Failure rules

- A release is not considered signed unless every binary artifact has a matching `.sig` bundle.
- A checksum mismatch blocks publication and requires investigation.
- Unsigned local or manual uploads must be labeled `experimental` and must not be referenced as stable.
- Do not ask users to disable TLS, package verification, or AppImage runtime checks to install Prompt.
