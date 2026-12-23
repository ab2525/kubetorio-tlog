# Posted to haoyuant/tomrade: https://github.com/haoyuant/tomrade/issues/918

Title: **Auto runs: when an agent is stuck, hand the ticket to a stronger agent once before asking the person**

### What you're trying to do

I leave auto runs going unattended. When an agent stalls or fails on a ticket, the ticket waits for me, even when a stronger agent could probably have finished it. Everything that depends on it waits too.

Auto runs already know how to hand a ticket over. When an agent hits a usage limit or runs out of balance, the next one takes over on the same branch, in the same worktree, with the last note (`takeOverLine` in `packages/night-shift/src/rules.ts`). A ticket that stalls, or whose session errors or ends early, goes to `needs-you` or `failed` instead. One whose checks fail stays delivered but isn't merged.

### What would help

An optional "escalate to" agent for an auto run, off by default:

- When a ticket stalls, ends without delivering, or fails its checks, hand it to that agent **once**, using the existing takeover.
- Tell the new agent why it was called in and what was already tried.
- If it gets stuck too, stop and ask the person, with both agents' notes.
- Keep the same permission limit. A stronger agent gets the ticket, not more authority.
- Don't escalate when the agent asked the person a question. That's already the right place for it.
- Count it against the run's spend limit, and show in the report which tickets were escalated and whether it helped.

### Anything else

- The current switch is between agents. The useful case is often the same agent with a stronger model, so the setting may need to name a model as well.
- Related: #887 (advisor model role) covers judgement calls inside Tomrade. This is about who works the ticket.
- I'd keep this a small policy in auto runs, not an orchestration graph, in line with `docs/architecture.md`.
- Bigger picture: I'm exploring a "software factory" on top of Tomrade, where work climbs from cheaper to stronger models and finally to a person. This is the smallest useful piece of it, and it stands on its own.

I read the source at `8ce2d53`; I haven't built or run a change.
