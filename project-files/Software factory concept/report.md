# Tomradery: a software factory you can walk around

Concept report, 2026-12-23. HI + AI: human intelligence and artificial intelligence, working the same floor.

![The mock floor: a software factory on top, a counting house below, joined by one belt](screenshots/overview.jpg)

## The short version

- **The idea holds up.** Tomrade becomes the engine of a software factory. Factorio, a TUI and a web UI are different windows onto it.
- **Two buildings, one loop.** The software factory builds and improves the system. The counting house handles high-volume cases. Repeated failures in the second become work for the first, and what the first ships changes how the second behaves.
- **Every department escalates the same way:** small model, stronger model, frontier model, then the Tomrade on duty: a person.
- **The first step is small.** Tomrade already hands a ticket from one agent to another on the same branch, but only when the first hits a usage limit. Doing the same when an agent is *stuck* is the first rung of the ladder.
- **Two things to settle early:** log entries don't say *which* human acted, and customer data must stay out of the ticket log.

The screenshots are a staged mock-up in the real Factorio client. Nothing on the floor is live. "How the mock was made" says exactly what was staged.

## Where the idea comes from

Steve Yegge's [The Counting House](https://steve-yegge.medium.com/the-counting-house-steve-yegge-83f5145cc35b) (October 2026) describes two systems that are close to opposites.

| | Wheelhouse, his software factory | Counting House |
|---|---|---|
| Work | Exploratory software development | Millions of similar cases a year |
| Agents | About 50, long-lived, with names and memory | Stateless clerks: one case, then exit |
| Freedom | Wide, with a few hard fences | Almost none; a policy row says what is allowed |
| Writes | Agents act directly | Clerks propose; a mechanical orchestrator executes |
| Improves by | Doctrine, handoffs, postmortems | Scoring models against human-graded cases |

He also describes running customer service tools at Amazon, where the top contact reasons were reviewed with Jeff Bezos every week and assigned to business owners to fix. This report calls that the **Bezos loop**: a customer problem is a bug report about the company.

Yegge presents the two systems side by side. Joining them into one loop is our addition.

## A walk around the floor

### Clerks and the ladder

![Senior clerks and specialists; the belt thins out at each step](screenshots/escalation.jpg)

Cases enter on the left. Many cheap machines handle most of them, and what they can't resolve moves right to fewer, stronger ones. The belt gets emptier at each step. If it doesn't, the cheap tier isn't doing its job, and you can see that without a chart.

### The Tomrade on duty

![A person at the decision desk, with the exception queue on the belt below](screenshots/principal-desk.jpg)

The end of the line is a person with a short queue: the Tomrade on duty. (The screenshots were taken before the name, so the sign says "The Principal".) This is the scarcest capacity in the building, and everything upstream exists to protect it.

### Front door and policy

![Policy rows as chests, with the PII gateway and vault](screenshots/policy.jpg)

Each chest is one policy row: which model, which tools, how much autonomy, who approves. Personal data is swapped for tokens at the gateway and stays in the vault.

### Intake

![Failure patterns arriving at the software factory](screenshots/intake.jpg)

Cases don't come up this belt. **Patterns** do. Forty failures with one cause become one ticket.

### Implementation

![Implementation: one agent crash-looping, one new version rolling out](screenshots/build.jpg)

One agent is on fire and one is being replaced with a new version. Both visuals already exist in Kubetorio for pods.

### Review

![Finished pull requests jammed in front of one working reviewer](screenshots/review.jpg)

The strongest argument for the whole idea. Implementation looks busy and healthy, and nothing is shipping, because one reviewer is working. A ticket list shows this as a number. Here it's a traffic jam.

## The core and its windows

    Factorio      TUI       Web UI       Chat
        \          |          |          /
         state out, events out, intents in
                       |
              Factory core (Tomrade)
         tickets, roles, policy, ladder, audit
              /                     \
     Software factory          Counting house
     agent sessions,           case engine, clerks,
     branches, PRs             vault, durable workflows

Each window does what it's good at:

- **Factorio:** seeing flow, spotting jams, pulling levers.
- **Web UI or TUI:** confusion matrices, policy tables, diffs, long conversations.
- **Chat:** decisions that need a person now.

No window owns any state. If Factorio is off, the factory keeps running.

## The escalation ladder

The proposal is recursive: each group of agents escalates to a more capable one, and the last step is a person, the Tomrade on duty. These rules should keep it honest.

**1. Intelligence and authority are separate.** A stronger model may understand a case better, but that doesn't entitle it to spend more money. Climbing the ladder buys judgement. Permission comes only from policy.

**2. Escalate on evidence, not on confidence.** Models are poor judges of their own certainty. Good triggers are things the system can observe:

- a check or test failed repeatedly
- the agent declined, with a reason code
- an independent judge disagreed
- the action is outside policy
- a time, token or retry limit was reached

**3. Some things skip the ladder.** Potential harm to a person, legal exposure, or money above a limit goes straight to a human. Three more models would only add delay.

**4. Carry the work up.** The next rung gets the case, what was tried and why it stopped. It doesn't start over.

**5. Send the lesson back down.** An escalation ends with an answer *and* a decision: a policy change, a ticket, or "one-off, ignore". Without this the same case climbs forever.

**6. Bound it.** A maximum number of rungs, a budget per case, and no going back down and up again.

**7. Bring the Tomrade on duty decisions, not cases.** One question, the options, a recommendation, and what happens if they don't answer. Measure how many arrive each day. If that number grows, the factory is getting worse.

The same shape fits both buildings: clerk to specialist to person, or implementer to stronger implementer to maintainer.

## What Tomrade already has

Read from the public source at commit `8ce2d53` (2026-12-10). Nothing was built or run.

| The factory needs | Tomrade today | Gap |
|---|---|---|
| Work items and dependencies | Tickets, epics, `blocks` | None for software work |
| Named kinds of worker | Roles, with preferred agents, permission limits and instructions | Two built in, implementer and reviewer. Every role is one of those two stages, so there is no planner stage |
| Unattended running | Auto runs with limits on time, spend, failures and concurrency | One run per project |
| Handing work to another agent | Same branch, same worktree, last note included | Only on a usage limit or an empty balance |
| A stronger model for hard calls | Optional advisor model role | For judgement calls inside Tomrade, not for working a ticket |
| Noticing trouble | A watchdog that flags stuck or looping runs | It tells the person and never touches the run |
| Several machines | Dispatch between an account's machines, and sharing a machine with another person | No shared factory across a team |
| A record of who did what | Append-only log with device and author | Author is `human`, `ai:…` or `sync:…`. It doesn't say which human |
| A live view | Plugins can add a layout beside Board, Table and Graph | No floor view in the source I read |

### Two decisions to respect

Tomrade's architecture document rules some things out on purpose:

- **"No orchestration graphs."** The ladder should be a small policy that auto runs follow, not a workflow-graph engine.
- **"No approval gates"** on agent writes, because every run can be undone. That works for a backlog. It doesn't work for a refund. The counting house needs real gates, which is another reason to keep it a separate engine.

### Plugin or core?

Tomrade's own rule is plugins first, and it fits.

- **Plugin:** the floor view, policy tables, factory-level tools, refusing writes that break policy.
- **Core:** the ladder inside auto runs, and human identity in the log.
- **Unproven:** whether a plugin can start tickets, and whether syncing through git is quick enough for a shared floor. Test both before designing around them.

## What to borrow from Kubetorio

| Kubetorio idea | Use in the factory |
|---|---|
| Player actions are intents, not commands | Every window submits intents; the core decides |
| Intent lifecycle: proposed, denied, submitted, confirmed, failed, timed out | The same states for any risky action |
| Modes: observe, dry run, operate | Close cousins of Yegge's autonomy tiers |
| The world is a projection and can be redrawn | Any window can crash and catch up |
| Thin mod, smart bridge | Windows hold no business logic |
| Kill switch, rate limits, one audit record per intent | Needed from the first write |

The Factorio mod, the wire protocol and the code that syncs the world can be reused. The bridge's model, layout and rendering are built around Kubernetes and would need a factory version. The protocol also has no operation for moving items along belts. The intent and policy pipeline is designed (milestone M5) but not built.

## Customer data

Keep it out of tickets. The log is append-only and synced through git, so deleting a ticket doesn't remove what it once said, and every synced machine has a copy. Agreements about who may process the data don't change that.

It must stay out of Factorio too. Every connected player receives the whole game state, and it's stored in the save file.

So the case engine holds the data. Tickets and belts carry case IDs, counts and reason codes.

## A path that can stop at any step

| Step | Build | Go on if |
|---|---|---|
| 0 | The mock floor | Done. Is it a place you want to go back to? |
| 1 | Ladder in auto runs: a stuck ticket goes to a stronger agent once, then to a person | Tickets get finished that would otherwise have waited for you |
| 2 | Read-only floor view as a Tomrade plugin, using real tickets | You open it without being reminded |
| 3 | The same live data in Factorio, with moving belts | You spot a jam there first |
| 4 | Real human identity in the log | Every approval names the person who gave it |
| 5 | A shared factory for two people, each with their own Tomrade | Two factories never pick up the same ticket |
| 6 | Counting house: contact reasons from call transcripts, in shadow only | It matches human-graded answers well enough to assist |

Steps 1 and 2 don't depend on each other. Step 6 needs a real stream of cases and a few hundred graded examples, so collecting those can start early.

## Risks

- **A pretty screensaver.** The main one. Steps 2 and 3 have tests for it.
- **Expensive ladders.** If most work climbs, it costs more than starting with the strong model. Track the share resolved at each rung.
- **A tired Tomrade on duty.** Too many decisions and the person starts approving everything.
- **Scope.** This could swallow Kubetorio. Keep the factory a separate project and let Kubetorio ship its V1.

## Decisions

Made by the project owner on 2026-12-23.

1. **Name:** Tomradery, with HI + AI as the tagline.
2. **Where it lives:** inside Tomrade, as plugins as far as possible. The clerks run on a separate durable workflow engine, connected by a bridge plugin.
3. **Who runs what:** each person has their own Tomrade and joins a shared factory.
4. **Who decides:** owners can be set by department, by kind of decision and by on-call rotation. There is always one designated owner at any moment: the Tomrade on duty.
5. **First counting-house case:** open. Transcription was suggested.

### Proposed details, not decided yet

- **The bridge stays narrow.** Failure patterns go up to Tomrade as case IDs, counts and reason codes. Approved policy versions come down.
- **Policy rows live in Tomrade**, so a change to what a clerk may do is reviewed like code.
- **Finding the Tomrade on duty:** the kind of decision picks the owner first, then the department, and the rotation says who that is now. No answer goes to a deputy. Nothing approves itself.
- **Transcription is the first step, and "why did this customer call?" the first case.** Transcription makes no decision that could be scored or escalated. The contact reason can be graded by people, writes to no customer system, and gives the Bezos chart straight away. The transcriber handles personal data, so it sits on the protected side of the PII gateway.

### Still to find out

- Whether two people's factories can pick up the same ticket before git sync catches up.

## How the mock was made

Factorio 2.1.25, with an isolated local server, the current Kubetorio mod and the real Steam client. The floor has 10 departments, 823 entities and 5 links, all drawn through Kubetorio's `render-fixture` command with no code changes. Neither log showed a desync or mod mismatch.

**Staged by console command, not by Kubetorio:** the items on the belts, the large titles and yellow captions, and the person at the desk. Quantities are illustrative.

To rebuild it, generate the fixture with `mock-floor.py`, apply it, then run `mock-floor-staging.py`. It expects the capture setup in `Main/KUB-43/factorio-demo-capture.md`, with that repository's `rcon.py` beside it.
