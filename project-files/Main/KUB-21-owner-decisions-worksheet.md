# KUB-21 — Owner decisions for spec §14 (worksheet)

Status: **ANSWERED AND RECORDED** in decision note `0002`: `.tomrade/docs/decisions/0002-owner-answers-to-spec-14-open-questions.md`.
One sub-point is still open: **Q6 pool sizing** (keyed per node or by count). It must be settled before M15 scale-down.

Source: `kubetorio-spec.md` §14, with context from §§3, 8, 9, 12, 13.

| # | Question | Needed before | Owner answer | Date |
|---|----------|---------------|--------------|------|
| 1 | Final name | M0 / M6 | Keep `kubetorio` | 2026-12-01 |
| 2 | Bridge language | **M0** | Go confirmed | 2026-12-01 |
| 3 | First real cluster; join access | First non-kind rollout | `linode-staging`, then `staging-njwe` and `staging-txdl`; nobody else gets join access at first | 2026-12-01 |
| 4 | Pod logs viewable? | M3 inspect | Yes: global switch + per-context setting (both must be on), both default off | 2026-12-01 |
| 5 | V3 Git provider | **M12** | GitHub (github.com) | 2026-12-01 |
| 6 | V4 Terraform provider, node join, pool sizing | **M13** / M15 | aws, docker, openstack, incus; existing playbooks join nodes once SSH-reachable; runner "pr to local" (current pipeline); **pool sizing open** | 2026-12-01 |
| 7 | Mod distribution | **M6** | Public mod portal listing | 2026-12-01 |

---

## 1. Final name
- ☑ **Keep `kubetorio`.** The name is final for the mod portal name, Go module path, Helm chart and repo. The `/kt-*` command prefix stays.
- Check the brand guidelines from §13 before using any logo (see Q7).

## 2. Bridge language
- ☑ **Go confirmed.** Decision note 0001 stands.

## 3. First real cluster and join access
- ☑ First real cluster: **`linode-staging`**, then **`staging-njwe`**, then **`staging-txdl`**.
- Each cluster goes through the §9 rollout order separately: `observe` → `dryrun` → `operate` on an allowlisted sandbox namespace.
- ☑ Join access: **nobody else at first**, so only the owner can join. Giving anyone else access later needs a new decision, because anyone who joins sees everything the bridge's read account can see (§9).

## 4. Pod logs
- ☑ **Logs may be viewable.** Two controls apply:
  - a **global switch**
  - the **per-context setting** from §9

  Logs show only when **both** are on, and **both default to off**.
- The docs and the toggle text must warn that every connected client receives the log lines and that they are stored in saves (§9).
- Spec change: §9 gains the global switch.

## 5. V3 Git provider
- ☑ **GitHub, on github.com (SaaS).** It is the first implementation behind the Git provider interface. Keep the API base URL configurable.

## 6. V4 Terraform
- ☑ Providers: **aws, docker, openstack, incus**.
  - `docker` or `incus` may suit the M14 no-cloud harness. This needs checking against the kwok / `terraform_data` + k3d option.
- ☑ Node-join path: Terraform creates the instance, then the owner's **existing playbooks join it once it is SSH-reachable**. The M15 states (instance created → joined → Ready) need to allow for this external playbook step.
- ☑ Runner: **"pr to local" is the current pipeline for now** (owner's wording). Confirm the exact meaning when M13/M14 are planned.
- ⚠ **Pool sizing: still open.**
  - ☐ Keyed per node (map/for_each): scale-down possible
  - ☐ By count: scale-down refused, per M15
  - ☐ Mixed, varying by provider

  Until this is decided, follow M15 as written: scale-down only for pools keyed per node.

## 7. Mod distribution
- ☑ **Public mod portal listing.**
- M6 packaging targets the Factorio mod portal as `kubetorio`. Spike S6's private copy is kept for development only.
- Before any logo appears on the portal page, check the Kubernetes/CNCF and Factorio/Wube brand guidelines. Reference vanilla graphics by path; don't redistribute them.

---

## Remaining
- Q6 pool sizing (keyed per node or by count). Needed before M15.
