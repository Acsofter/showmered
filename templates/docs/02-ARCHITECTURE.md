# 02 · Architecture

<!--
  TEMPLATE. The map a new agent needs in order not to get lost, and nothing more. Do not describe every
  file (the code does that, or graphify); describe what you CANNOT see by reading a single file: how a
  request flows, where the seams are and what must not be crossed.

  Keep it in the present tense and true. If something is a plan, it goes in an ADR or a prompt, not here.
-->

## 1 · Overview

<!-- 5-10 lines or a Mermaid diagram: main components and how they talk to each other. -->

```mermaid
flowchart LR
  User --> Frontend --> API --> DB[(Database)]
```

## 2 · Code map

| Path | What lives there | Must not |
|------|------------------|----------|
| `<path>/` | <responsibility> | <what is not done here, e.g. "call the DB directly"> |

## 3 · The path of a typical request

<!-- Step by step, with file:symbol. It is what saves a new session the most context. -->

1. Enters through `<file:symbol>`.
2. ...

## 4 · Seams (single points of control)

<!-- Where ALL access control, validation, money, clock… goes through, and how you check that nobody
     skips it. They link to the invariants in /direction §4. -->

| Seam | Where | Who must go through it | How it is checked |
|------|-------|------------------------|-------------------|
| <access control> | `<file>` | <every view> | <contract test> |

## 5 · Environments and deployment

<!-- Which environments exist, how it is deployed, what differs between local and production (what can
     only be tested in the real environment goes here, explicitly). -->
