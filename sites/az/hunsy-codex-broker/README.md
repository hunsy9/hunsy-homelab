# Codex broker pilot (NOT applied)

The site values pin the published amd64 CI tag `sha-61b2f2f`. An Argo Application manifest exists locally with manual sync only, but it has not been committed, pushed, or applied; root-app would discover it if pushed. Do not sync the Application or switch clients until the client key Secret and credential bootstrap are ready.

## Intended ownership

- The three cluster bots send only model requests to one broker; the broker alone writes its `/opt/data/auth.json` on a persistent PVC. Kubernetes Secret is not its OAuth write target. It has one replica with `Recreate` strategy; the initContainer seeds image-bundled `/opt/data/tools` only, never OAuth credentials.
- Bots authenticate to the broker with a *different* client key from a namespace Secret; they eventually lose their read-only `hermes-auth-json` mount. NetworkPolicy and key distribution still need design and testing.
- Mac Hermes **continues direct local Codex inference**. It does not need to call the cluster, and Mac routing/port-forwarding is not part of this design. The Mac Codex CLI and Hermes should not share a borrowed token copy; inspect `auth.adopt_external_logins` separately before any approved Mac config change.

## Credential uncertainty and cutover gate

On 2026-11-29, read-only metadata inspection found the Mac Hermes access token expiring 2026-12-09, while the shared cluster Secret's token expired 2026-11-10. The Mac Codex CLI carries a different refresh token for the same account. Distinct token strings and a future access-token expiry **do not prove independent refresh-token families** or that a refresh grant remains usable.

The official Hermes credential-pools documentation warns that two logins to the *same* OpenAI account may share a token family and a new login may revoke the earlier one. The security documentation separately recommends Hermes and Codex CLI use their own login with borrowing disabled. Because these statements are not a guarantee of independent long-lived grants for this particular Mac/cluster pair, neither copying the Mac auth store nor signing the cluster into the same account is a safe unattended cutover. Do **not** perform a new cluster login merely to test without the user's explicit acknowledgment that the active Mac session might need re-authentication.

Before any live credential change: review a reversible test window, protect the Mac's current work, choose a source/re-login method, and decide what happens if Mac or broker loses authorization. If independent logins fail, the alternatives are a single shared login owned by one broker (Mac routing required), another independently subscribed account, or a different model provider. Do not claim Mac-direct plus broker-direct on one account is reliable until refresh/continued inference from **both** have been observed.

## Proposed incremental validation (not applied)

1. Build and locally test an immutable broker image with an empty PVC and fake credentials. Check that image/manifests contain no OAuth material; complete authorization, network and error-handling review.
2. With a separate approval for possible Mac session invalidation, establish a single broker-owned login using a supported device-code flow in its writable PVC. Do not import or copy the Mac Hermes or Codex CLI auth file, and do not use the expired shared cluster Secret.
3. Test broker model inference and a controlled refresh/restart, **then test Mac Hermes inference and its next refresh**. If either fails, stop; repair using a fresh sole-owner login or revisit the topology, not a stale token copy. Preserve credentials only in protected storage; never print them.
4. Only after both credential paths prove usable, switch one bot through the broker and verify a real model call; then migrate the other two and remove their old OAuth mounts. Do not infer model health from Deployment Ready, Discord connectivity, or Argo Healthy.

## Security and recovery

A shared bearer key lets its holder consume inference quota. The pilot currently accepts only text-only streaming `gpt-6.1-sol` via `POST /responses` with an 8 MiB request limit; no per-client rate limits, full response-size limits, or media support are proven. `/health` is unauthenticated; `/ready` reads auth without refreshing and cannot prove inference. Upstream 401/403 bodies are masked as generic 502. Review network isolation, client key handling, provider compatibility, and backup/re-login before exposure. Kubernetes Secret values and OAuth files never enter Git.

The older Secret is not a rollback source after token rotation. A broker failure requires its *current* auth store from protected backup or a new login, followed by a real model call.

So far only local fake-refresh tests, a valid-access-token loopback inference probe, a local broker-container boot without credentials, Helm render/lint and a server-side dry-run have been observed. Real Codex refresh, PVC-backed Pod boot, Mac/cluster simultaneous credential longevity and Discord E2E remain unverified.
