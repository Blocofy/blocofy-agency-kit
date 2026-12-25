# Blocofy Agency Kit

Agent skills for building a website on **Blocofy CMS** from brief to launch.
Six skills, one of which (the orchestrator) decides which of the others to use.
They follow the open [Agent Skills](https://agentskills.io) format, so any
agent that loads that format can read them: Claude Code, Codex CLI, Gemini CLI,
Copilot CLI, Cursor, OpenCode, Amp and others. The maintainers have built sites
with the kit only in Claude Code so far; the [install table](#install-the-skills)
says what is tested, what is partly checked and what is not.

The kit holds no client or personal data. Every site-specific value is read at
runtime from your own site folder.

## One site, one folder

One site is one folder, called the **site folder** in this file and in the
skills. It may be a project folder you already have or a new empty one, with
any name, anywhere. Always start your agent inside that folder, never in a
parent folder.

```
One site:
  my-site/          <- the site's files live here; start your agent here

Several sites:
  site-a/           <- start your agent here to work on site A
  site-b/           <- a separate terminal and a separate agent session for site B
```

- Everything that belongs to a site (the agent's connection file, `AGENTS.md`,
  the theme, build files) stays in that site's folder. Put none of it in a
  parent folder: several agents read configuration from parent folders too and
  would apply it to every site below.
- With one site you may install the skills into the site folder. With several
  sites, install them once per machine and keep the site folders side by side.

## Türkçe hızlı başlangıç

Bu depo, yapay zekâ ajanınıza Blocofy CMS üzerinde briften yayına kadar site kurmayı öğreten altı
skill (beceri paketi) içerir. İçinde müşteri verisi yoktur. Her site tek bir klasördür ve ajan hep
o klasörün içinde başlatılır. Birden çok siteniz varsa her siteye ayrı klasör açın.

Anahtar ya da token kopyalamazsınız. Blocofy'ye iki kez tarayıcıdan giriş yaparsınız: biri CLI, biri
ajanınız için. Node 22.20 veya üstü gerekir.

1. **Skill'leri ve CLI'yi kurun** (bilgisayar başına bir kez). Claude Code'da:
   `claude plugin marketplace add Blocofy/blocofy-agency-kit`, ardından
   `claude plugin install agency-kit@blocofy`. Diğer ajanlarda:
   `npx skills add Blocofy/blocofy-agency-kit --skill '*' -g`. CLI için:
   `npm i -g @blocofy/cli@latest`. CLI daha önce kurulduysa da çalıştırın: 2. adım son sürümü geçici
   indirir, ajan ise bilgisayarınızdaki sürümü kullanır ve 0.19'dan eskisiyle çalışmaz.
2. **Klasörü siteye bağlayın.** Kendi terminalinizde:
   `npx @blocofy/cli@latest agent setup ./sitem --site <site> --agent <ajanınız>`. `<site>`, sitenizin
   `.myblocofy.com` ile biten URL'sinin ilk parçasıdır. Komut tarayıcıyı açar, onayınızı alır ve
   klasöre ajanınızın bağlantı dosyasını yazar.
3. **Ajanı o klasörde açın ve Blocofy bağlantısını onaylayın.** İzin ekranında iki ayrı
   **Yayınla** kutusu vardır. **Sayfalar → Yayınla** işaretli kalsın: ajan yeni temanın sayfalarını bununla
   hazırlar. **Tema dosyaları → Yayınla** kutusunun işaretini kaldırın: kit bunu kullanmaz. Tema
   değişikliğini önizlemeye bakıp siz onaylarsınız. Sayfa izni teknik olarak canlı sayfaları da kapsar;
   ajan canlıda bir şey değiştirmeden önce size sorar.
4. **İsteğinizi yazın:** örneğin "bu müşteri için yeni bir Blocofy sitesi kur".

0.6 sürümünden geliyorsanız [Moving from 0.6](#moving-from-06) bölümüne bakın. Ayrıntılı kılavuz
aşağıda ve İngilizce: [Install the skills](#install-the-skills), [Connect a site](#connect-a-site).

## What you need first

| Need | Why | Where |
|---|---|---|
| An agent that loads Agent Skills and can connect to an MCP server | it reads the skills and does the work | see the table in the next section |
| A Blocofy site you can sign in to | the kit builds on it. The browser sign-in is open to the site's owner and to a partner agency's team on that site; other team members cannot approve it | https://blocofy.com |
| Node 22.20 or newer | the universal installer needs it, and it also covers the Blocofy CLI and the QA scripts | https://nodejs.org |
| The Blocofy CLI, 0.19 or newer | connects the folder, sends theme files and images | `npm i -g @blocofy/cli@latest` |
| `curl`, `bash` | the helper scripts | preinstalled or from your package manager (`brew`, `apt`, `winget`). On Windows use Git Bash or WSL: the commands in this file are bash |
| Playwright with a browser | page checks and reference recon | installed in the site folder; the agent asks when it needs it, or run `npm i playwright && npx playwright install chromium` there |
| The GSAP skills (optional, recommended) | motion guidance the theme skill refers to | installed in the next section |
| An image-generation MCP server (optional, paid) | only if you want generated images or video. The media skill is written for the Freepik/Magnific server and has been used only from Claude Code | your agent's MCP or connector settings |

Nothing else is required. The concept phase and the reference-site recon run
on the kit alone. One optional QA check, the legacy-pattern sweep, downloads
the `modern-web-guidance` package through `npx` when it runs.

## Install the skills

This section was checked on 2026-11-20. Agents change quickly, so trust the
Status column:

- **tested**: the maintainers have built sites with the kit in this agent. The
  browser sign-in of version 0.7 is newer than those builds.
- **partly checked**: the maintainers installed the skills with the universal
  installer (version 1.7.4) and confirmed with the agent's own commands what
  the Status cell says. No agent session was run and nobody has built a site
  in it yet.
- **docs only**: the steps follow the agent's documentation as of 2026-11 and
  have not been run by the maintainers.

### Pick your agent

| Agent | Recommended install | Other route | Status |
|---|---|---|---|
| Claude Code | plugin | none | tested |
| Codex CLI | universal installer | plugin (not run) | partly checked: the installer places all six skills in `.agents/skills`, where the Codex documentation says it reads them, and Codex 0.162 accepted the connection file of version 0.6; no session run |
| Gemini CLI | universal installer | none | partly checked: `gemini skills list` (0.30) lists all six skills; Gemini CLI loaded the connection file of version 0.6; no session run |
| OpenCode | universal installer | none | partly checked: `opencode debug skill` (1.14) lists all six skills and `opencode debug config` resolved the connection file of version 0.6; no session run |
| Copilot CLI | universal installer | plugin (not run) | docs only |
| Cursor (now Grok Build; same `.cursor/mcp.json`) | universal installer | none | docs only |
| Amp | universal installer | none | docs only |
| Devin and Windsurf | universal installer | none | docs only; reads no connection file from the folder, see "Connect a site" step 3 |
| Any other agent that loads Agent Skills | universal installer, if it lists your agent | none | docs only |

### Claude Code: the plugin

```bash
claude plugin marketplace add Blocofy/blocofy-agency-kit
claude plugin install agency-kit@blocofy
claude plugin marketplace add greensock/gsap-skills    # optional motion companion
claude plugin install gsap-skills@gsap-skills
```

The plugin installs for your user account, so the skills are available in
every site folder. Update with `claude plugin update agency-kit@blocofy`, then
restart Claude Code. To install from a copy of this folder instead of GitHub:
`claude plugin marketplace add /path/to/blocofy-agency-kit`.

A team can have Claude Code offer the plugin to everyone who opens a site
folder by committing this to that folder's `.claude/settings.json`:

```json
{
  "extraKnownMarketplaces": {
    "blocofy": {
      "source": { "source": "github", "repo": "Blocofy/blocofy-agency-kit" }
    }
  },
  "enabledPlugins": { "agency-kit@blocofy": true }
}
```

### Every other agent: the universal installer

[`npx skills`](https://github.com/vercel-labs/skills) copies the skills into
the folder your agent reads. It needs **Node 22.20 or newer**.

```bash
# One site: run it inside the site folder. The skills go into that folder.
npx skills add Blocofy/blocofy-agency-kit --skill '*'

# Several sites: add -g to install once for your user account.
npx skills add Blocofy/blocofy-agency-kit --skill '*' -g

# Both forms ask which agents to install for. To skip the questions, name
# the agents with -a and add -y.
npx skills add Blocofy/blocofy-agency-kit --skill '*' -a codex -a gemini-cli -g -y

# Optional motion companion.
npx skills add greensock/gsap-skills -g

# Update later.
npx skills update -g
```

- **Install all six skills together** (`--skill '*'`). They call each other's
  scripts as neighbouring folders, so a partial install breaks.
- Agent names for `-a` include `codex`, `gemini-cli`, `github-copilot`,
  `cursor`, `opencode`, `amp` and `windsurf`. The installer's own list has
  more.
- By default the installer links each agent to one shared copy. Add `--copy`
  if you want plain copies.
- The installer sends usage data unless you set `DISABLE_TELEMETRY=1`.

### Codex CLI and Copilot CLI: the plugin route (not run)

Both agents document a plugin install, and this repository carries the
manifests for it. The maintainers have not run either. Use it instead of the
universal installer, not together with it.

```bash
# Codex CLI: then type /plugins in a Codex session, install agency-kit, start a new session.
codex plugin marketplace add Blocofy/blocofy-agency-kit

# Copilot CLI
copilot plugin marketplace add Blocofy/blocofy-agency-kit
copilot plugin install agency-kit@blocofy
```

### Duplicates: one install per agent

A duplicate matters only inside one agent: the same skill listed twice. So
give each agent one install. Do not combine an agent's plugin with an
installer copy for that same agent.

Different agents do not collide. According to their documentation, Claude
Code reads its plugins and `~/.claude/skills` and does not list
`~/.agents/skills`, while Codex CLI, Gemini CLI, Copilot CLI, Cursor, OpenCode
and Amp read `~/.agents/skills`, most of them next to a folder of their own. The Claude Code
plugin for one person and the installer for Gemini CLI or Codex CLI for
another, or both on the same machine, is fine.

Two documented overlaps: OpenCode and Amp also read `~/.claude/skills`, and
Amp also reads the Claude Code plugin cache. On a machine that already has the
Claude Code plugin, check whether Amp lists the skills before you install them
for Amp.

### The setup script

`setup.sh` checks the tools in the table above and helps with the install. It
needs a clone of this repository. It installs no packages and edits no shell
or system file.

```bash
git clone https://github.com/Blocofy/blocofy-agency-kit
bash blocofy-agency-kit/setup.sh --agent claude-code    # installs the two Claude Code plugins
bash blocofy-agency-kit/setup.sh --agent codex          # other agents: prints the installer commands
bash blocofy-agency-kit/setup.sh --agent codex --run    # ... and runs them
bash blocofy-agency-kit/setup.sh --help
```

If you leave out `--agent`, the script assumes `claude-code` and says so in
its first line. It prints what is missing and where to get it, and ends with a
`RESULT:` line. Exit code 0 means done, 1 a step failed, 2 a prerequisite is
missing. It no longer prepares a site folder: `blocofy agent setup` does that.

## Connect a site

There is no key to create or paste. You sign in through the browser twice, once
for the CLI and once for the agent. Blocofy's own guide is in the panel under
**Başlarken** (Getting started) and at https://docs.blocofy.com (in Turkish).

1. **Install the skills and the CLI** (once per machine): the section above,
   and `npm i -g @blocofy/cli@latest`. Run it even if you installed the CLI
   before: step 2 downloads the newest version just for that command, while the
   agent uses the one installed on your machine and stops if it is older
   than 0.19.

2. **Connect the folder.** Run this in your own terminal. The folder may be new
   or one you already have:

   ```bash
   npx @blocofy/cli@latest agent setup ./my-site --site <site> --agent <agent>
   ```

   `<site>` is the first part of the site's `.myblocofy.com` address. Agent
   names: `claude-code`, `codex`, `gemini-cli`, `github-copilot`, `cursor`,
   `opencode`, `amp`, `windsurf`. The command opens the browser, asks you to
   approve the CLI, and then writes to the folder which site it belongs to
   (`.blocofy/`), the site's address in your agent's connection file, and the
   missing `.gitignore` lines. It keeps other servers in the connection file and
   stops if that file already has a different `blocofy` entry. It publishes
   nothing and can be run again.

3. **Open your agent in that folder and approve its connection.** The
   Blocofy screen has two boxes called **Yayınla** (Publish), and both may
   already be ticked:

   - **Sayfalar → Yayınla** (Pages): keep it ticked. The agent needs it to
     prepare the pages of a new theme. Adding it later means starting the
     current theme work again.
   - **Tema dosyaları → Yayınla** (Theme files): untick it. The kit does not use
     it, and with it the agent could put a theme live without your approval.

   | Agent | How to sign it in | Connection file |
   |---|---|---|
   | Claude Code | type `/mcp`, pick `blocofy` | `.mcp.json` |
   | Codex CLI | open it once and trust the folder, then run `codex mcp login blocofy` | `.codex/config.toml` |
   | Gemini CLI | type `/mcp auth blocofy` | `.gemini/settings.json` |
   | OpenCode | run `opencode mcp auth blocofy` in the folder | `opencode.jsonc` |
   | Amp | run `amp mcp approve blocofy` in the folder, then open Amp | `.amp/settings.json` |
   | Copilot CLI, Cursor | it asks when it first connects | `.mcp.json`, `.cursor/mcp.json` |
   | Devin and Windsurf | add the address the command printed to the agent's own MCP settings | none in the folder |

   The table follows each agent's documentation. The maintainers have signed in
   this way only from Claude Code.

4. **Say what you want**, for example "start a new Blocofy site for this
   client". The agent checks both sign-ins, reads the site's name back to you,
   and adds the files it needs (`AGENTS.md`, `.blocofy-build/`, `theme/`).

What the agent can and cannot do with these sign-ins: it works on drafts and
asks you before anything visitors can see changes. A theme change goes live
only after you have seen its preview and approved it. The Pages permission also
covers pages that are already live: there the agent asks first because the kit
tells it to, not because Blocofy stops it.

**If something is refused**

- Ask the agent to run the `blocofy-platform` skill's doctor script. It names
  what is missing: the CLI version, the CLI sign-in, the folder's site or the
  connection file.
- "Not signed in" for the CLI: run the command from step 2 again.
- "Not signed in" for the agent: repeat step 3.
- `SECRET_STORE_UNAVAILABLE` (WSL, or Linux without a desktop): the CLI found no
  system keychain. Install `secret-tool` and use a desktop session, or add
  `--insecure-storage` to the command from step 2; the sign-in is then kept in a
  plain file that only your user can read.
- The skills run shell commands that need network access. An agent that runs
  commands in a sandbox (Codex CLI does by default) must be allowed network
  access for this folder, or it will ask you to approve those commands.
- To write the connection file by hand, copy it from the template's `mcp/`
  folder (`plugins/agency-kit/skills/blocofy-platform/assets/site-template/mcp/`).
  Its README names the file for each agent.

**Several sites.** Run step 2 once in each site's folder. The folder decides
which site the CLI and the agent work on, so check the site name the agent
reads back.

## Moving from 0.6

Version 0.6 used an API key and a CLI token in `.env.local`. Your theme and
build files stay as they are.

1. Update the skills (`claude plugin update agency-kit@blocofy`, or
   `npx skills update -g`) and the CLI (`npm i -g @blocofy/cli@latest`).
2. Open a **new terminal** and do not load `.env.local` in it. The old
   variables conflict with the folder's site and the CLI refuses to run.
3. In your agent's connection file, delete the old `blocofy` entry. It carries
   a header that expects the key. OpenCode: also delete the lines that start
   with `//`, or the setup command cannot read the file.
4. Run step 2 of "Connect a site" in the same folder, then step 3.
5. Delete the `BLOCOFY_*` lines from `.env.local`. In the panel, under *Ayarlar
   → Bağlantılar ve anahtarlar*, close the old API key and CLI token if nothing
   else uses them. Only the site owner sees that screen.
6. A theme work that was started with the old key stays with that key. Finish
   it from the panel or cancel it there, and let the agent start a new one.

In a folder from 0.6, `AGENTS.md` still tells the agent about keys. The agent
does not overwrite it: ask it to show you the difference from the template and
update the file with it.

## Advanced: API keys

The kit does not use API keys. Blocofy still has them for jobs with no person
at a browser, such as a CI pipeline that pushes theme files. The site owner
creates one in the panel under *Ayarlar → Bağlantılar ve anahtarlar*. Keep it in
the CI system's secret store. Do not put it in a site folder and do not give it
to an agent. The variables the CLI reads in CI are in the
[CLI's documentation](https://www.npmjs.com/package/@blocofy/cli).

## Several people or several agents on one site

- **Connection files sit side by side.** Each agent reads only its own
  connection file (documented by each agent), so `.mcp.json`,
  `.gemini/settings.json`, `.codex/config.toml` and the others can all be in
  the same site folder.
- **Add an agent later** by running the setup command again in the same folder
  with the other name: `npx @blocofy/cli@latest agent setup . --site <site> --agent <other agent>`.
  It adds that agent's connection file and leaves the others alone.
- **`AGENTS.md` is shared.** Codex CLI, Copilot CLI, Cursor, OpenCode and Amp
  read it by their documentation. Gemini CLI reads it when
  `.gemini/settings.json` has `"context": {"fileName": ["AGENTS.md", "GEMINI.md"]}`;
  the agent proposes the line if it is missing. Claude Code reads it through the
  one-line `CLAUDE.md`, which the agent adds.
- **`.blocofy-build/STATE.md` is the handover** between people and between
  agents. This is how the kit is built: the orchestrator skill reads it at the
  start of every session and continues from there.

The rest is the maintainers' advice, not something an agent or Blocofy
enforces:

- One writer at a time. Do not run two agents in the same site folder at once.
- Each person signs in with their own Blocofy account, on their own machine (the
  site's owner, or a member of the partner agency's team on that site). A
  theme work belongs to the person and the agent connection that started it, so
  finish it before you hand the site over. If you cannot, the next person starts
  a new work from the committed files. Pages live in the work, not in the
  theme files: before a handover, have the agent save the page documents, the header
  and footer sections and the theme settings in the folder and commit them.

## Language

The skill texts are in English, except `site-build-method` and its client
templates, which are in Turkish. The agent reads both and answers in the
language you write in. Blocofy's documentation is in Turkish.

## Skills

Some agents show plugin skills with a prefix, for example
`agency-kit:blocofy-platform` in Claude Code.

| Skill | What it does |
|---|---|
| `blocofy-orchestrator` | Runs the site build step by step, remembers where you are, and leads the choice of a design concept with you. |
| `blocofy-platform` | Knows how to read and change a Blocofy site safely, and when a change needs your yes. |
| `blocofy-theme-kit` | Holds the rules for writing a Blocofy theme: sections, styles, header and footer, motion and accessibility. |
| `blocofy-media` | Plans, generates and uploads images and video for the site as consistent sets, and checks the cost first. |
| `blocofy-qa` | Checks a change in a real browser page and tells you whether the site is ready to publish. |
| `site-build-method` | Describes the full agency process in Turkish, from an approved prototype to sign-off, launch checklist and handover. |

## Site folder layout

`blocofy agent setup` writes the first files. The agent creates the rest during
a build.

```
<site folder>/
├── .blocofy/           # project.json: which site this folder belongs to;
│                       # local.json: the current theme work, gitignored
├── AGENTS.md           # tells any agent what this folder is and the rules for it
├── CLAUDE.md           # only for Claude Code: one line, @AGENTS.md
├── .gitignore
├── .mcp.json           # or your agent's connection file; holds only an address
├── .blocofy-build/     # STATE.md, brief.md, design-dna.json, content-model.json,
│   │                   # media-registry.json, credits.md, NOTES.md
│   ├── concept/        # home comp, direction board, coverage matrix
│   └── session/        # short-lived preview links, gitignored
├── theme/              # blocofy CLI push source
└── content/            # page documents, media briefs
```

## For contributors

- Skills never contain a literal site URL, token, brand name or client fact.
- No skill asks for a key: access is by browser sign-in, and
  `scripts/keyless-lint.sh` fails when such a step comes back. Brand and voice
  live in the server-side Site DNA, build artifacts in `.blocofy-build/`,
  short-lived preview links in `.blocofy-build/session/`.
- Site-specific lessons stay in the site folder's `.blocofy-build/NOTES.md`.
  Lessons that hold for every site get promoted into this repo by pull request
  (the orchestrator's Phase 7 retro asks).
- Run `scripts/keyless-lint.sh`, `scripts/test-setup.sh` and
  `scripts/leak-lint.sh` before every push. Put your own client and site
  names in `scripts/leak-lint.local` (one regex per line, gitignored) so they
  are checked without being published.
- The version is in two files: `plugins/agency-kit/.claude-plugin/plugin.json`
  (the source) and `plugins/agency-kit/plugin.json` (the portable manifest for
  other agents). Change both together; `scripts/leak-lint.sh` fails if they
  differ.
- The Codex marketplace file is `.agents/plugins/marketplace.json`; the Claude
  Code one is `.claude-plugin/marketplace.json`.
- The template's `gitignore` is stored without the dot, because the universal
  installer does not copy dotfiles.
- Recheck "Install the skills" and step 3 of "Connect a site" against each
  agent's documentation at every release, and update the date and the Status
  cells.

## License

MIT, see `LICENSE`.
