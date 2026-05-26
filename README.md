# Claude Code: From Zero to "Holy Fuck" in One Afternoon

A guide for getting Claude Code installed, configured, and doing things that make you question why you ever coded without it.

## Quick Start

```bash
git clone https://github.com/philmcneely/claude-code-quickstart.git
cd claude-code-quickstart
chmod +x setup.sh
./setup.sh
```

The setup script will:
1. Install Claude Code CLI (if not already installed)
2. Set up a starter `CLAUDE.md` with the Karpathy principles
3. Walk you through installing the 5 recommended plugins
4. Show terminal configuration tips

---

## Part 1: Install Claude Code

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

Close and reopen your terminal, then verify:

```bash
claude --version
```

### Authentication

**Option A: Anthropic Account (simplest)**

If you have a Claude Pro/Max subscription:

```bash
claude
```

It opens a browser to authenticate. Log in, approve, done.

**Option B: GitHub Copilot Proxy (use your existing Copilot sub)**

```bash
npx copilot-api@latest start --claude-code
```

Follow the prompts for GitHub device auth, pick a model, paste the launch command in a new tab.

Known limitations: no web search, 60s timeout on long thinking, community-maintained proxy. **Option A is recommended.**

---

## Part 2: Your First Session

```bash
mkdir ~/my-first-project && cd ~/my-first-project
git init
claude
```

Try this:

```
> create a Python flask app with a homepage that shows the current weather for Austin, TX
```

Watch it create files, write code, install deps, and start the server. That's agentic coding.

### Key Commands

| Command | What it does |
|---------|-------------|
| `/help` | Show all commands |
| `/clear` | Fresh conversation |
| `/resume` | Pick up where you left off |
| `Shift+Tab` | Toggle plan mode (think before acting) |
| `Esc` | Cancel current generation |
| `Ctrl+C` | Exit |

---

## Part 3: Set Up Your CLAUDE.md

A `CLAUDE.md` tells Claude Code how to behave. The setup script installs `starter-claude.md` to `~/.claude/CLAUDE.md` — edit it to match your stack and preferences.

The four principles (from Karpathy, ~141K GitHub stars):

1. **Think before coding** — surface tradeoffs, don't assume
2. **Simplicity first** — minimum code that solves the problem
3. **Surgical changes** — touch only what you must
4. **Goal-driven execution** — define success criteria, loop until verified

### CLAUDE.md Hierarchy

| File | Scope |
|------|-------|
| `~/.claude/CLAUDE.md` | Global — applies to ALL projects |
| `./CLAUDE.md` | Project root — this project only |
| `./src/CLAUDE.md` | Directory-specific — when working in src/ |

---

## Part 4: Skills and Plugins

### Built-in Power Moves

These work out of the box:

```
> refactor all the API routes to use async/await instead of callbacks
> this test is failing: [paste error]. find the bug and fix it
> I just cloned this repo. explain the architecture
> look at my uncommitted changes and create a commit with a good message
```

### The Starter Pack (5 plugins)

Install inside a Claude session. Use `/plugin marketplace` to browse and verify current names — the marketplace evolves fast.

```
/plugin install superpowers
/plugin install frontend-design@claude-plugins-official
/plugin install webapp-testing@claude-plugins-official
/plugin install claude-code-setup@claude-plugins-official
```

For document generation (xlsx, pptx, docx, pdf), search the marketplace:
```
/plugin marketplace
```
Look for individual document skills (`xlsx`, `pptx`, `docx`, `pdf`) — they may be separate packages rather than a single bundle.

| Plugin | What it does |
|--------|-------------|
| **superpowers** | TDD-enforced agentic workflow (208K stars) |
| **frontend-design** | Forces design direction before CSS |
| **webapp-testing** | Headless browser verification |
| **claude-code-setup** | Scans your project, recommends skills/hooks |

### The 8-Skill Rule

Every installed skill's description loads into context on every message. Past 8-12 skills, you pay a "context tax" — slower responses, less accuracy. Install what you need, delete what you don't, audit monthly.

### Useful Slash Commands

| Command | What it does |
|---------|-------------|
| `/init` | Auto-generate a CLAUDE.md by analyzing your project |
| `/review` | Code review your recent changes |
| `/simplify` | Rewrite the last diff to be cleaner |
| `/debug` | Analyze stack traces |
| `/schedule` | Turn any prompt into a recurring task |

---

## Part 5: Learn Agentic Coding (4 Hours)

### Hour 1: See It Think

```bash
mkdir ~/learn-agentic && cd ~/learn-agentic && git init && claude
```

**Exercise 1 — Build from a description:**
```
> build me a personal expense tracker CLI in Python. I want to add expenses
  with a category and amount, list them, and see totals by category.
  Store data in a local SQLite database.
```

**Exercise 2 — Break it, then fix it:**
```
> add a bug to the expense tracker on purpose — something subtle that
  won't crash but gives wrong totals. then walk me through how you'd find it
```

### Hour 2: Work With Existing Code

```bash
cd ~ && git clone https://github.com/pallets/flask.git && cd flask && claude
```

```
> explain how Flask's routing system works. trace what happens from when
  a request hits the server to when my view function gets called
```

Then:
```
> add a simple request counter middleware that logs how many requests
  each endpoint has received
```

### Hour 3: The Transformation Moment

```bash
cd ~/learn-agentic && claude
```

```
> turn this CLI expense tracker into a web app with Flask. keep the same
  SQLite backend. add a dashboard page that shows a pie chart of spending
  by category. make it look clean.
```

One prompt. CLI to web app with data visualization. Then push it:
```
> add user authentication so multiple people can track their own expenses
  separately. use Flask-Login with username/password.
```

### Hour 4: Your Own Project

```bash
mkdir ~/my-real-project && cd ~/my-real-project && git init && claude
```

```
> I want to build [your idea]. let's discuss the architecture before
  writing any code. what are the key decisions we need to make?
```

---

## Cheat Sheet

```
Install:         curl -fsSL https://claude.ai/install.sh | bash
Start:           cd your-project && claude
Init project:    /init
Plan mode:       Shift+Tab
Review code:     /review
Resume session:  /resume
One-shot:        claude -p "your task here"
Exit:            Ctrl+C
```

## The Mental Model

Old way: You write code. You run it. You debug it. You write more code.

Agentic way: You describe what you want. Claude writes it, runs it, debugs it, and iterates. You steer, review, and make the important decisions.

**Be specific about what you want, but don't tell it how.** Describe the outcome. Let it figure out the implementation. Redirect when it goes off course.

---

## Community Resources

| Repo | What it is |
|------|-----------|
| [obra/superpowers](https://github.com/obra/superpowers) | TDD-enforced agentic workflow (94K stars) |
| [hesreallyhim/awesome-claude-code](https://github.com/hesreallyhim/awesome-claude-code) | Curated directory of skills, hooks, and frameworks |
| [anthropics/claude-code-action](https://github.com/anthropics/claude-code-action) | Official GitHub Actions — Claude reviews your PRs |
| [affaan-m/ECC](https://github.com/affaan-m/ECC) | Most comprehensive production harness |
| [VoltAgent/awesome-claude-code-subagents](https://github.com/VoltAgent/awesome-claude-code-subagents) | 100+ specialized subagent definitions |
