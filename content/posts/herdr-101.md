---
title: "Herdr 101, four things that should not die together"
date: 2026-12-04T09:00:00+11:00
tags: ["Herdr", "herdr-core", "Coding agents", "Terminal", "Architecture"]
categories: ["AI", "Tooling"]
description: "Herdr pulls the terminal, the agent, the machine and the UI apart, so killing a window no longer kills the work."
---

Five coding agents are running in five terminal tabs. One asked a question twenty minutes ago and is still waiting, very politely. Then the terminal app updates itself and all five are gone.

Herdr's fix is ***decoupling***. ==The terminal, the agent, the machine and the UI stop sharing a fate.==

My first question was whether the old Herdr ***TUI*** already did this. It survives a closed window. A restart of its own background server still ends every program, and herdr-core is built so that it does not.

## TL;DR

| | |
|---|---|
| The pain | Agents share a fate with whatever shows them or runs them. The window closes or the background daemon restarts, and the agents die |
| The catch of Herdr TUI | It survives a closed window. A restart of the ***TUI server*** still ends every program |
| What herdr-core does | Decouples them. The window, the core and the terminals can each fail or update alone |
| What it is | ***herdr-core***, a ***daemon*** with a ***CLI*** called ***hc***, plus a desktop app and phone apps on top. ***Apache 2.0*** |
| How it works | Three layers. Every screen is a thin client. The core is the one daemon they all connect to. Holder processes keep the terminals alive under the core |
| What is left | A reboot still ends every program. After a core crash the panes come back and the programs do not |
| Skip it if | One agent in one tab is enough |

## The pain, before herdr-core decoupled

A ***coding agent*** such as ***Claude Code*** or ***Codex*** is a long running program in a terminal. In a plain terminal the program belongs to the window.

Both Herdr designs put a daemon behind the window. In Herdr TUI it is the TUI server. In herdr-core it is the core. This post keeps the word server for the first and core for the second.

| Pain | Plain terminal | Herdr TUI | herdr-core and the Herdr app |
|---|---|---|---|
| **Window lifetime** | The window closes and every agent dies | Fixed. The TUI server keeps the processes | Fixed. The core keeps them |
| **Daemon lifetime** | No daemon | **Not fixed.** A TUI server restart ends every program | A holder process keeps the terminal open. The core can restart or update and the agent keeps running |
| **Visibility** | A blocked agent looks like a busy one. An agent has no way to cough | Fixed by reading the screen, with one manifest per known agent | The program declares its own state with ***OSC 7501*** |
| **Orchestration** | One agent cannot start, watch or wait for another | Fixed. `herdr agent start`, `herdr agent prompt`, `herdr agent wait` | `hc run`, `hc send`, `hc wait` |
| **Reach** | One more SSH window to keep open | Fixed. `herdr --remote` over SSH | A machine is an address, `box/t3` |
| **Client lock in** | One window, one user | **Still there, in my reading.** The API is shaped around panes, tabs and layouts | The core speaks in terminals. Desktop, phone and scripts are all clients |
| **Rigid UI** | Whatever the app shipped with | Panes and layouts can be scripted. The screen is still the TUI | The UI is files an agent can edit |

Read the middle column. ==Herdr TUI already fixed four of the seven. What it could not fix sits in its architecture, where the TUI server and the terminals are one piece and the API is shaped like the screen.==

***tmux***, the old ***terminal multiplexer***, fixes the first row and knows nothing about agents.

## Four things that should not die together

{{< diagram "herdr-layers" "Read it top down. Every dotted line can be cut and nothing under it ends." >}}

| Thing | Used to be tied to | Now lives in |
|---|---|---|
| **Terminal** | The window, or in Herdr TUI the TUI server | A holder process, managed by the core |
| **Agent state** | Whatever is on screen | The program, which declares it |
| **Machine** | An open SSH session | Its own core, reached by address |
| **UI** | The app binary | Plain files on disk |

A ***view*** is any client that shows terminals, such as the window, the phone or `hc attach`. ==A view can die and nothing under it notices. The core can restart and the holders keep the terminals.==

## Daemon

herdr-core is a daemon, a program that stays running in the background and draws nothing. The window arranges terminals and the core runs them. Holder processes keep the terminals open, one for each terminal by Jordan Newman's account.

```bash {title="run it and come back"}
hc run --bg --name web bun dev    # start in the background, return
hc ls                             # what is running
hc attach web                     # take it over, ctrl+\ lets go
hc read --lines 60 web            # read output without attaching
```

| Close or stop | What happens | Why |
|---|---|---|
| The window | Terminals keep running | The window is a view |
| A pane or a tab | That terminal ends | It is the terminal's own slot |
| The core, by `hc update` or a plain ***SIGTERM*** | Terminals keep running | A ***holder process*** keeps each terminal open |

The first row is switching off the monitor. The second is killing the program. The third is the new one.

==Who holds the terminal decides what dies.==

{{< diagram "herdr-holder" "The dashed frame is what lives or dies together. In herdr-core the core sits outside it." >}}

In Herdr TUI the TUI server holds the terminal, so restarting it ends the agent. In herdr-core a holder process does, so the core can restart under it.

## CLI and API, one surface

==An agent types the same `hc` commands a person does.==

```bash {title="one agent drives another"}
hc run --bg --name review codex "review src/x.rs. Done: hc send $HC_TERMINAL_ID"
hc wait review
hc send review "also check the tests"
hc wait --children all
```

The parent gets a note when a child needs attention or ends. Children end with their parent unless started with `--outlive-parent`.

Under the CLI is a socket, and `hc schema` prints the API as ***OpenRPC***. Anyone can write a client. Jordan Newman's write up notes the API is still marked as a preview.

## Protocols

| Hop | Protocol | Carries |
|---|---|---|
| Client to core, control | Local socket, a ***Unix socket*** on Linux and macOS, a ***named pipe*** on Windows | ***JSON-RPC 2.0***, one message per line |
| Client to core, terminal bytes | A framed binary mode on the same connection, switched on by the client | The live terminal, for `hc attach` |
| Program to core | OSC 7501, the ***Program Status Protocol*** | A state and an app name |
| Core to remote core | ***SSH*** | Terminals on another machine |
| Schema | OpenRPC from `hc schema` | The API description |

The socket and wire rows come from Jordan Newman's write up. Herdr's own pages do not spell them out.

OSC 7501 is the interesting one. A program prints an ***escape sequence***, a short run of bytes the terminal acts on.

```bash {title="report a state"}
printf '\e]7501;state=blocked:app=my-agent\e\\'
```

The core README says an agent can report that it is working, done, blocked or in error. A program that says nothing has no status. Manners are now part of the protocol.

## Remote

Each machine runs its own core. The local one reaches it over SSH.

```bash {title="another machine"}
hc machine add my-ssh-host --name box        # register the SSH host once, call it box
hc run --on box --cwd /srv/app cargo test    # run something over there
hc attach box/t3                             # take over that terminal from here
```

`t3` is a terminal here. `box/t3` is a terminal over there. Programs and files stay on the remote machine, and the local core brings its terminals into the same list.

## Space, Tab, Pane, and the UI is files

The desktop app is one client of the core. It organises work in three levels.

| Term | What it is |
|---|---|
| ***Space*** | Work on one machine, usually one repo |
| ***Tab*** | A space has tabs |
| ***Pane*** | A tab splits into panes, for terminals or mod panels side by side |
| ***Layout*** | How the window is divided |
| ***Mod*** | A short JavaScript program that draws a panel, a menu or a dialog |

**The UI is files.** Layout, sidebar, tabs, keys and themes live in `~/.config/herdr-app`. Save a file and the window reloads it. A broken edit keeps the last good version and reports the error.

An `AGENTS.md` in that folder explains the files to an agent, so the agent can rebuild its own cockpit.

## Was the old TUI not enough?

For a closed window, it was. Herdr TUI already runs its own daemon, the TUI server. `ctrl+b q` detaches, `herdr` reattaches, and the processes keep running in between.

The catch of Herdr TUI is one layer down. The TUI server and the terminals are **tightly coupled**, in three ways.

| Coupling in the TUI | Evidence in the TUI docs | What herdr-core does |
|---|---|---|
| **Terminal life is tied to the TUI server** | Server restart, processes keep running. No | A holder process keeps each terminal open while the core restarts or updates |
| **The TUI server speaks in UI shapes** | The API is `pane.split`, `tab.create`, `layout.apply` | The commands are `run`, `attach`, `read`, `send`, `wait`. Any client draws it its own way |
| **Agent knowledge is built in** | State is read off the screen with a manifest per agent. An integration can report through `pane.report_agent`. No OSC 7501 in the TUI docs | No list of agents. Any program reports with OSC 7501 |

The first row is the one that hurts. This is what dies in each design.

| Event | Plain terminal | Herdr TUI | herdr-core |
|---|---|---|---|
| Window closes | Programs die | Programs live | Programs live |
| The daemon restarts, TUI server or core | No daemon | Programs gone, layout returns | Terminals and screens kept |
| Update | No daemon | A compatible TUI server keeps running, others need a restart. `--handoff` is experimental | `hc update`, terminals keep running |
| Reboot | Programs die | Programs die | Programs die |

==The TUI decoupled the window from the work. herdr-core also decouples the daemon from the work, the API from the layout, and the status from a list of known agents.==

The TUI is not a client of herdr-core. Herdr's FAQ says the two do not share agents, and that the TUI keeps its own server.

Herdr has not said officially why it built a second daemon. I have read both sets of docs and used both products for weeks, and I think the coupling is the main driver. With the core cut loose, the Herdr app is only one client of the core API, and every view is free to show the work its own way.

To me that is a step closer to an agentic OS.

## Technology

What it is built from.

| Part | Technology |
|---|---|
| Core | Rust, static builds on Linux |
| TUI | One Rust binary, no Electron |
| App window | ***GPUI*** with ***Ghostty***'s terminal engine |
| Control channel | JSON-RPC 2.0 as plain JSON, one message per line |
| Terminal channel | Framed binary on the same connection, for a live terminal |
| Change feed | Events, followed with `hc events` |

## What herdr-core still does not fix

These are what is left after the decoupling. They are not the pain it set out to fix.

| Left over | Detail |
|---|---|
| **Reboot** | A reboot ends every program. Herdr's own FAQ says the programs stop too |
| **Core crash** | A clean stop and an update keep terminals. After a crash, the app README says kept panes come back in their last folders with a fresh shell, unless the program can resume itself |
| **Holder loss** | If a holder is lost, the README says its abandoned programs are ended |
| **Two daemons** | The TUI server and the core share nothing. An agent started in one does not show in the other |
| **Mods are trusted code** | Not sandboxed. A mod from a stranger is a script from a stranger |
| ***Telemetry*** | Usage telemetry is on by default in releases. Settings → Privacy turns it off |
| **Install script** | The installer is `curl` piped into `sh`. Read it first |
| **Preview API** | Marked as a preview, by Jordan Newman's account. It may still change |

Herdr's home page FAQ says programs stop when herdr-core stops, while the core README says a plain SIGTERM keeps terminals and screens. This post follows the README, which is the more specific of the two.

## What to take from it

**Decouple by lifetime.** ==Ask what should die together.== A window and a build should not. A daemon upgrade and a running agent should not either, and that second cut is the one the TUI missed.

**Declare state.** ==One line from the program beats a parser for every program.== That line is OSC 7501. The price is silence from the ones that do not cooperate.

**One surface for people and agents.** ==An agent that needs a second API to do what a person does with a command will always be a step behind.==

## Try it

```bash {title="install on Linux and macOS"}
curl -fsSL https://releases.herdr.dev/core/install.sh | sh
```

```powershell {title="install on Windows"}
powershell -c "irm https://releases.herdr.dev/core/install.ps1 | iex"
```

**Platforms.**

| | Runs on | Note |
|---|---|---|
| **herdr-core** | Linux and macOS on x86_64 and aarch64, Windows on x86_64 | Windows needs `sh` on the path for templates. Git for Windows has one |
| **App** | macOS on Apple silicon, Linux, Windows 10 1803 or newer | Linux needs a working Vulkan driver. Intel Macs build from source |

Then four things to try, in order.

```bash {title="four things to try"}
# 1. start something long running, then see it listed
hc run --bg --name web bun dev
hc ls

# 2. report a state by hand
printf '\e]7501;state=blocked:app=my-agent\e\\'

# 3. add a second machine and run something on it
hc machine add my-ssh-host --name box
hc run --on box --cwd /srv/app cargo test

# 4. with the Herdr app installed, read this before an agent edits the UI
cat ~/.config/herdr-app/AGENTS.md
```

## Is it worth it

It is worth a look for anyone running several agents and losing track of which one is waiting. The TUI covers that from inside a terminal. The core is the pick for a desktop window, a phone, or a daemon restart that must not end the agents.

Mustr, the cockpit inside [Zoocraft](/zoocraft/), runs on herdr-core and the Herdr app. That has turned out to be a very good option.

For one agent in one tab, a plain terminal is still less to run.

## Glossary

Hover a marked term anywhere above to see its meaning. Click it to land here.

| Term | Meaning |
|---|---|
| Apache 2.0 | A permissive open source licence. Commercial use and changes are allowed, and it carries a patent grant |
| Claude Code | Anthropic's coding agent. It runs in a terminal |
| CLI | Command line interface. A program driven by typed commands |
| Codex | OpenAI's coding agent, also run from a terminal |
| coding agent | An AI program that reads a codebase, runs commands and edits files toward a goal |
| daemon | A program that runs in the background with no window of its own. The TUI server and herdr-core are both daemons |
| decoupling | Splitting parts so one can fail or change without taking the others with it |
| escape sequence | A run of bytes a program prints for the terminal to act on, not to display |
| Ghostty | A terminal emulator. Its engine is also usable as a library |
| GPUI | The UI framework from the Zed editor |
| hc | The command line for herdr-core |
| herdr-core | Herdr's newer daemon, called the core in this post. Every client connects to it, it manages the holder processes, and it draws nothing |
| holder process | A process that holds a terminal open outside the core, so the core can restart or update while the agent keeps running |
| JSON-RPC 2.0 | A small protocol for calling a function in another program, with requests and replies as JSON |
| Layout | In the Herdr app, a file that says how the window is divided |
| Mod | In the Herdr app, a short JavaScript program that draws a panel, a menu or a dialog |
| named pipe | The Windows way for two programs on one machine to talk |
| OpenRPC | A standard format for describing a JSON-RPC API |
| OSC 7501 | The escape sequence a program prints to report its state to herdr-core. OSC stands for Operating System Command |
| Pane | In the Herdr app, one part of a split tab |
| Program Status Protocol | Herdr's name for the OSC 7501 convention |
| SIGTERM | The signal an operating system sends to ask a program to stop cleanly. The program gets a chance to tidy up first, unlike a crash or a forced kill |
| Space | In the Herdr app, the work on one machine, usually one repo |
| SSH | Secure Shell. An encrypted connection to another machine |
| Tab | In the Herdr app, one page of a space |
| Telemetry | Usage data an app sends back to its maker |
| terminal multiplexer | A tool that runs several terminal sessions in one window and keeps them alive when the window closes |
| tmux | The best known terminal multiplexer |
| TUI | Text user interface. An app drawn with characters inside a terminal |
| TUI server | The daemon of the older Herdr TUI. It holds the terminals itself, so restarting it ends the programs |
| Unix socket | An endpoint on the file system that lets two programs on one machine talk |
| view | Any client that shows terminals, such as the desktop window, the phone app or `hc attach`. Closing one ends nothing |

## References

Checked on 4 December 2026.

- Herdr, [herdr-core README](https://github.com/herdrdev/herdr-core). Install commands, the four states, holder processes, child terminals and remote addresses.
- Herdr, [desktop app README](https://github.com/herdrdev/herdr-app). Spaces, tabs, panes, mods, reload, telemetry and platforms.
- Herdr, [herdr-core page](https://herdr.dev/core/). The `hc` examples and the OSC 7501 example.
- Herdr, [home page and FAQ](https://herdr.dev), [TUI docs](https://herdr.dev/tui/docs/) and [TUI README](https://github.com/ogulcancelik/herdr)
- Jordan Newman, [herdr explained: herdr-core, desktop, TUI, and mobile](https://insertcodingpun.substack.com/p/herdr-explained-herdr-core-desktop), 2026. The socket and protocol details.
- Moritz Förster, [Herdr desktop app: A hub for AI coding agents](https://www.heise.de/en/news/Herdr-desktop-app-A-hub-for-AI-coding-agents-11508175.html), heise, 2026
- Mateo Di Loreto, [Herdr App in depth](https://mateo.build/en/blog/herdr-architecture-mods-terminal-agents/), 2026
- Sébastien Dubois, [Herdr](https://www.dsebastien.net/herdr/), 2026
