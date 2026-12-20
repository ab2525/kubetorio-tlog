---
title: "Owner answers to spec §14, including Terraform pool sizing and runner profiles"
status: accepted
date: 2026-12-20
areas: ["naming","language","rollout","join access","pod logs","git provider","terraform","node join","node pools","scale-down","distribution","packaging"]
supersedes: "0002"
---

# Owner answers to spec §14, including Terraform pool sizing and runner profiles

## Context

Decision 0002 recorded the owner's answers to spec §14 but left the Q6 pool-sizing sub-point open. On 2026-12-20 the owner answered that question and clarified the runner names. KUB-134 requires a decision note that updates or supersedes 0002.

## Decision

1. Name: kubetorio is final for the mod portal, Go module, Helm chart and repository; the /kt-* command prefix stays.
2. Bridge language: Go is confirmed; decision 0001 stands.
3. Clusters: after kind, first linode-staging, then staging-njwe and staging-txdl. Each goes through observe → dryrun → operate in a sandbox namespace. Join access remains owner-only at first.
4. Pod logs: allowed only when both the global switch and per-context setting are on; both default off. Warn that every connected client receives log lines and saves retain them.
5. V3 Git provider: GitHub (github.com), behind a provider interface with a configurable API base URL.
6. V4 Terraform:
   - Providers: aws, docker, openstack, incus.
   - Node join: Terraform creates the instance; existing playbooks join it once SSH-reachable. Bridge states must allow instance created → joined → Ready.
   - Pool sizing: keyed per node everywhere, using stable map/for_each identities. No count-sized pools.
   - Runner profiles: prod and local. prod uses the pr runner: the bridge opens a pull request changing the pool size and the existing pipeline plans/applies it. local uses the local runner: the bridge runs Terraform itself for labs and development. Default to prod for real clusters and local for labs.
7. Distribution: public Factorio mod portal listing, subject to the brand-guideline checks in spec §13.

## Alternatives considered

Count-sized pools, mixed sizing by provider, a single unnamed PR runner, or a single local-only runner. Count sizing was rejected because M15 cannot safely target a specific instance for scale-down. Mixed sizing was rejected because the owner wants one consistent rule.

## Consequences

Spec §14 is now fully closed. M13/M14 must model stable per-node keys and the prod/local runner profiles. M15 scale-down can target an exact node in every pool. This note carries forward all other answers from 0002 unchanged while superseding it to close Q6.
