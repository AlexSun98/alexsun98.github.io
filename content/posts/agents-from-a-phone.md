---
title: "Three ways to steer a coding agent from your phone"
date: 2026-12-13T00:30:00+11:00
tags: ["Tailscale", "Herdr", "Remote Control", "Mustr", "Claude Code", "Remote access"]
categories: ["AI", "Engineering"]
description: "An agent stops to ask a question and nobody is at the desk. Tailscale with Herdr, Claude Remote Control and a chat bot all fix it, and they break in different places."
---

A coding agent stops to ask a question. It runs on a cloud ***VM***, a virtual machine, or on your own laptop, and you have only your phone with you. The question waits until you are back at a keyboard. Or you want to start one more job before you leave, and the only way in is a VPN that lives on the laptop.

Three routes get a phone to those agents. ***Tailscale*** with ***Herdr*** gives the phone a private network and a login on the laptop. Claude ***Remote Control*** makes the machine dial out to Anthropic, and the phone meets it there in the Claude app. A chat bot, ***Mustr***'s off-desk loop here, sends the agent's question to a chat app like Telegram, Slack or Jira, and your reply goes back in. They break in different places, and that decides which one you want.

## TL;DR

All three routes fix the same problem. An agent waits for you while you are away, and its VM sits behind a private network.

| Route | How it works | Pick it if |
|---|---|---|
| Tailscale and Herdr | The phone logs in to your laptop, which reaches the VMs. A live terminal | You want a live terminal on the machine |
| Claude Remote Control | The VM dials out to Anthropic. The phone meets it in the Claude app | You want to answer questions and send jobs to a Claude Code session |
| Chat bot | The agent sends its question to Telegram, Slack or Jira. Your reply goes back in | You want the agent to reach out, so you never watch it |

Skip all three if you never leave your keyboard.

## The pain, before any route

An agent that stops for a decision is idle from that moment, however long you take to notice. The cost is the whole gap between its question and your answer.

The VMs make it worse. They sit on Azure, AWS or another cloud, kept off the public internet. They answer only over a ***VPN***, a private tunnel into a closed network, and the VPN lives on the laptop. The obvious fix is an ***SSH*** app, SSH being an encrypted login to another machine, and it hits the same wall.

**Blocked agent, waiting on a question**
- Tailscale and Herdr: a banner in the Herdr app while it is open.
- Remote Control: a push, then answer in the Claude app.
- Chat bot: the question arrives in your chat app, and your reply goes back in.

**Unreachable VMs, VPN only**
- Tailscale and Herdr: through the laptop, which is on the VPN. The other way is open SSH on the VM, best avoided.
- Remote Control: the VM dials out. Starting it needs one login.
- Chat bot: the loop sits with the agent and sends messages out to the chat tool.

**Open ports, nobody will open one**
- Tailscale and Herdr: none on the VMs. Port 22 on the laptop.
- Remote Control: none, says Anthropic.
- Chat bot: depends on how the bot is set up.

**Hands on the terminal, to read a log**
- Tailscale and Herdr: a live terminal.
- Remote Control: Claude Code sessions, no shell of your own.
- Chat bot: chat messages only, no terminal.

**Setup, work before the first result**
- Tailscale and Herdr: an SSH server on the laptop, a key, Tailscale on laptop and phone.
- Remote Control: one command and the Claude app.
- Chat bot: Mustr, plus a bot on the chat tool.

No route wins every row. The next section shows where each one breaks.

## How it works

{{< diagram "phone-routes" "Read each row left to right. In the top row the laptop is the one hop. In the middle row nobody dials the VM. In the bottom row the phone only talks to the chat tool. Duet is a separate app from Claude, and it is not checked here." >}}

Every dotted line is a link that can drop. In the top row a drop at the laptop cuts the whole route. In the middle row the VM keeps its own connection, so the phone can come and go. In the bottom row the phone never reaches the machine, only the chat tool.

**The laptop becomes the door.** Herdr's mobile page says the phone talks to herdr-core on each machine over SSH, so the laptop needs an SSH server to log in to. Herdr lists Windows, macOS and Linux for that machine, and each adds the server its own way. On Windows you add ***OpenSSH Server***, the part that accepts the login. On a Mac you turn on Remote Login under System Settings, General, Sharing. On Ubuntu and similar Linux you run `sudo apt install openssh-server`. Tailscale then gives the laptop a ***MagicDNS*** name that works on any network. From there the laptop's own SSH config reaches the VMs over the VPN.

```powershell {title="Windows, is the laptop ready"}
# running, and starts with Windows
Get-Service sshd
# the 100.x address, behind the DNS name
tailscale ip -4
# the app's user, after the backslash
whoami
```

One detail bites on Windows. Microsoft says a member of the local Administrators group has keys read from `C:\ProgramData\ssh\administrators_authorized_keys` instead of the usual `~\.ssh\authorized_keys`. A correct key in the wrong file is refused.

**The VM dials out.** `claude remote-control` asks once to enable it, then waits and shows a URL. It registers with the Anthropic API and polls for work over outbound HTTPS. Anthropic's page says it opens no inbound ports and keeps commands and file access on the machine. The phone's Claude app meets it there.

```bash {title="on the VM, in the repo folder"}
# asks once to enable, shows a URL
claude remote-control
# a name that shows in the Claude app
claude remote-control --name api
```

To get a push when the agent needs you, sign in to the Claude app with the same account and organization. Then turn on **Push when actions required** in `/config`. Questions and permission prompts stay open until you answer.

I do not scan sessions to see which agent is waiting. I want the agent to reach out. Remote Control can push to the phone for this. Claude Duet is said to be more proactive, and to count sessions on the VMs against one shared plan limit.

**The agent messages you.** Mustr's off-desk loop watches a run. When the run waits for you, the loop sends the question and actions to a messaging tool like Telegram, Slack or Jira, reads your reply, and types it into the waiting session. You answer in a chat message and never open a terminal. Use this channel safely, and enforce it with restricted permissions and gates.

## What has to stay awake

{{< diagram "phone-awake" "Each frame holds what must stay up. Red means all of it together. Green means that one machine is enough." >}}

Look at where the agent runs.

- **Tailscale, agent on the laptop.** The laptop must be on.
- **Tailscale, agent on a VM.** The laptop, the VPN and the VM must all be up, because the laptop is the way in.
- **Remote Control.** Only the machine with the agent, a laptop or a VM.
- **Chat bot.** The machine with the agent and the loop, and the chat tool.

Keep `claude` running inside a ***terminal multiplexer***, a tool that keeps a session alive after you close SSH. Tmux is one, and Herdr is another.

If the machine sleeps, Remote Control reconnects when it wakes. If the machine loses its internet connection for about ten minutes, `claude remote-control` quits. Run the command again to bring the session back to your phone.

## How it compares

Route 1 is the one where you type into a shell yourself, and it has a door to guard. Route 2 needs a plan that supports it, and it is the quick try. Route 3 comes to you, and you answer only in chat. They do not conflict, so you can run more than one.

## What it costs

Each route has its own price. Read the one you are thinking of.

### Route 1, Tailscale and Herdr

| Cost | What it means |
|---|---|
| The laptop is the only door | If it sleeps, or drops Tailscale or the VPN, the route is gone |
| An SSH server to look after | Port 22 opens on the laptop, so limit it to Tailscale |
| A key on every VM | Each VM needs the phone's key too |

### Route 2, Claude Remote Control

| Cost | What it means |
|---|---|
| No shell of your own | A line that starts with `!` goes to Claude as a message |
| It must keep running | Closing SSH ends it, unless it runs in tmux or Herdr |
| It quits when offline | About ten minutes without internet and it quits. `--continue` can resume the session for about four hours |
| The record leaves the machine | Anthropic stores the transcript while you are connected |
| Setups it skips | Bedrock, Foundry, Zero Data Retention, a gateway, and more |

### Route 3, Chat bot

| Cost | What it means |
|---|---|
| You need Mustr | The off-desk loop is part of Mustr, not a stand-alone tool |
| The chat tool sees it | The question and your reply pass through Telegram, Slack or Jira |
| Chat only | No terminal, so you cannot read a log yourself |
| It needs guard rails | Restrict its permissions and keep the gates on |

## What to take from it

**Count the open doors.** ==A route with no open door has a different risk from one with a door you guard.== Remote Control opens no door. The transcript leaves the machine instead.

**Find the hop that sleeps.** ==The weak link is the machine in the middle that nobody counts as infrastructure.== On route 1 that is your laptop, and a laptop sleeps. An idea to fix it is to put that hop on a VM that is on all day and night, so the laptop can sleep. I have not tried this yet.

**Match the route to the job.** ==Use a live terminal to do the thing, a session to have the thing done, and a chat message to be asked.== Running more than one is fine.

## Try it

Start with Remote Control. It needs no server and no key on the laptop, only one login on the VM.

```bash {title="route two, on a VM"}
# space shows a QR code for the app
claude remote-control
```

For the Tailscale route, do these five steps in order. On Windows, [download this check script](/scripts/Test-HerdrRemoteAccess.ps1) and read it first. It only reads and changes nothing. Then run it to see which step is missing.

```powershell {title="Windows, from the folder with the script"}
powershell -ExecutionPolicy Bypass -File .\Test-HerdrRemoteAccess.ps1
```

1. **Tailscale.** Install it on the laptop and the phone. Sign in to the same account on both.
2. **SSH server.** Turn it on, on the laptop. Then limit port 22 so only Tailscale can reach it.
   - Windows: add OpenSSH Server.
   - Mac: turn on Remote Login.
   - Ubuntu: run `sudo apt install openssh-server`.
3. **Key.** Add the phone's public key on the laptop. On Windows with an admin account, the file is `C:\ProgramData\ssh\administrators_authorized_keys`. Anywhere else, it is `~/.ssh/authorized_keys`.
4. **Herdr app.** Enter the laptop's address, your user and the port.
5. **VMs.** With the laptop on the VPN, add the same key on each VM. Check that herdr-core is installed on each one.

For the chat bot, start with [the Zoocraft map](/zoocraft/map.html) to see where the off-desk loop fits.

## Is it worth it

Use the Tailscale route if you want a live terminal on a VM from anywhere, and you are happy to run an SSH server on the laptop. Use Remote Control if you want to send a job and get the answer back, and your plan supports it. Use the chat bot if you want the agent to come to you, and you can run Mustr. Skip all three if your agents never wait on you.

## Glossary

Hover a marked term anywhere above to see its meaning. Click it to land here.

| Term | Meaning |
|---|---|
| Herdr | Herdr's apps for running coding agents in terminals, on desktop and phone |
| MagicDNS | Tailscale's feature that gives each device a DNS name |
| Mustr | The operations layer of Zoocraft. It hands out work, runs each ticket by its recipe and reaches you when you are away |
| OpenSSH Server | The part that accepts SSH logins. Windows adds it as an optional feature, Ubuntu as the `openssh-server` package |
| Remote Control | Claude Code's feature for steering a local session from the Claude app |
| SSH | Secure Shell. An encrypted login to another machine |
| Tailscale | A private network for your own devices, made by Tailscale |
| Terminal multiplexer | A tool that keeps terminal sessions running on a machine after you disconnect, so you can attach again later. Tmux is one |
| VM | Virtual machine. A computer you rent in the cloud, on Azure, AWS or another provider |
| VPN | Virtual private network. A private tunnel into a closed network |

## References

Checked on 14 December 2026.

- Anthropic, [Remote Control](https://code.claude.com/docs/en/remote-control). The start command, outbound connection, local and cloud split, offline behaviour, plans, and push notifications.
- Microsoft, [OpenSSH Server configuration for Windows](https://learn.microsoft.com/en-us/windows-server/administration/openssh/openssh-server-configuration). Where sshd reads keys for administrator accounts.
- Tailscale, [MagicDNS](https://tailscale.com/kb/1081/magicdns). The one line definition.
- Zoocraft, [the map](/zoocraft/map.html). The off-desk loop and where it sends each question.
- Apple, [Allow a remote computer to access your Mac](https://support.apple.com/guide/mac-help/allow-a-remote-computer-to-access-your-mac-mchlp1066/mac). Where Remote Login is turned on.
- Ubuntu, [OpenSSH server](https://ubuntu.com/server/docs/how-to/security/openssh-server/). The package name and the authorized keys file.
- Herdr, [herdr-core](https://herdr.dev/core/). Programs keep running after the app closes.
- Herdr, [mobile app](https://herdr.dev/mobile/), [connecting machines](https://herdr.dev/docs/connecting-machines/) and [persistence and remote access](https://herdr.dev/tui/docs/persistence-remote/). The phone talks to herdr-core over SSH, and a banner shows when an agent needs you.
