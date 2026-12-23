# CTF Toolkit Guide

One note per challenge. Screenshots, web clips, Kali output and AI answers all go to the **active challenge**.

## Setup
Do this once. You need the three toolkit files: `ctf`, `ctf.lua` and `kali-ctf.zsh`.

### 1. Kali: turn on SSH
```bash
sudo systemctl enable --now ssh
hostname -I    # note the VM's IP
```

### 2. Mac: connect to Kali
Add this to `~/.ssh/config`, filling in your values:
```text
Host kali
  HostName <vm-ip
  User <kali-user>
```
Then:
```bash
ssh-keygen -t ed25519    # skip if you already have a key
ssh-copy-id kali
ssh kali                 # should log in without the Kali password
```

> [!tip] If your key has a passphrase
> Run `ssh-add --apple-use-keychain ~/.ssh/id_ed25519`. The toolkit can't answer passphrase prompts.

### 3. Mac: install the toolkit
Skip any app you already have. Run this once, from the folder with the three files:
```bash
brew install --cask hammerspoon claude-code
mkdir -p ~/.local/bin ~/.hammerspoon
install -m 755 ctf ~/.local/bin/ctf
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
cp ctf.lua ~/.hammerspoon/
echo 'require("ctf")' >> ~/.hammerspoon/init.lua
```

### 4. Kali: install the logger
Still on the Mac, in the same folder:
```bash
scp kali-ctf.zsh kali:.kali-ctf.zsh
ssh kali "echo 'source ~/.kali-ctf.zsh' >> ~/.zshrc"
```
Open a new terminal on both the Mac and Kali.

### 5. Sign in and allow permissions
- [ ] Run `claude` once in a Mac terminal and sign in
- [ ] Open Hammerspoon and turn on **Launch at login**
- [ ] In System Settings → Privacy & Security, allow Hammerspoon under **Accessibility** and **Screen Recording**
- [ ] Choose **Reload Config** from the Hammerspoon menu
- [ ] Allow control of Chrome the first time you clip from it

### 6. Keep CTF notes out of git (optional)
Logs, credentials and flags get committed with the vault. To prevent that:
```bash
echo 'Security/CTF/' >> ~/obsidian-notes/.gitignore
```
This also leaves these notes out of any git backup, including this guide if it is in that folder.

### 7. Test it
- [ ] Mac: `ctf new test --ip 127.0.0.1` creates a note with no Kali warning
- [ ] Kali: press Enter, then `r echo hello $IP` prints `hello 127.0.0.1`
- [ ] ⌃⌥⌘P adds that output to the note
- [ ] ⌃⌥⌘S adds a screenshot
- [ ] ⌃⌥⌘A gets an answer

If everything passes, delete the `htb/test` folder and start a real challenge with `ctf new`.

## Cheat sheet


| Hotkey | Action                                               |
| ------ | ---------------------------------------------------- |
| ⌃⌥⌘S   | Screenshot a region into the note                    |
| ⌃⌥⌘C   | Clip the selected text (adds the page URL in Chrome) |
| ⌃⌥⌘N   | Quick timestamped note                               |
| ⌃⌥⌘P   | Pull new Kali logs into the note                     |
| ⌃⌥⌘A   | Ask Claude, save the answer                          |

| Mac terminal | Action |
|---|---|
| `ctf new NAME --ip IP` | Start a challenge |
| `ctf use NAME` | Switch challenge |
| `ctf status` | Show the active challenge |
| `ctf ask "question"` | Ask from the terminal |
| `ctf writeup` | Draft `writeup.md` |

| Kali | Action |
|---|---|
| `r CMD` | Run and log a command |
| `rs CMD` | Record an interactive session |
| `$IP` / `$CTF` | Current target / challenge name |

## Workflow

### 1. Start
Boot Kali and connect the VPN, then on the Mac:
```bash
ctf new Cap --ip 10.10.10.245
ctf new "Baby RSA" --platform picoctf --ai full
```
The platform defaults to `htb` and the AI mode to `hints`. In Kali, press Enter once to refresh `$IP`.

### 2. Hack in Kali
```bash
r nmap -sCV $IP
r gobuster dir -u http://$IP -w /usr/share/wordlists/dirb/common.txt
rs nc -lvnp 4444
```
- Use `r` for commands that print output and finish. Ctrl-C still saves the log.
- Use `rs` for shells, listeners, `ssh`, `ftp` and `msfconsole`. Type `exit` to end and save.
- To log a whole pipeline: `r sh -c "cat users.txt | sort -u"`

> [!tip] Logging commands on the target
> `r` and `rs` only exist in Kali, not on a box you've SSH'd into. To capture a session on the target, launch the shell with `rs` from Kali so the whole thing is recorded:
> ```bash
> rs ssh alpine@$IP
> ```
> Do your work, type `exit` on the target to end it, then `ctf pull` on the Mac. Recording happens on the Kali side via `script`, so nothing needs installing on the target — it works even on a minimal box. A plain `ssh` (without `rs`) is **not** logged.

### 3. Capture as you go
- ⌃⌥⌘S for anything visual
- ⌃⌥⌘C for useful research
- ⌃⌥⌘N for ideas and dead ends, which make the writeup better
- Fill in **Creds and flags** by hand

### 4. Ask Claude
⌃⌥⌘A pulls the latest finished logs first, so there is no need to paste output. Good questions:
- What stands out in the nmap scan?
- What haven't I tried yet?
- Explain why this privesc works.
- What is in my last screenshot?

> [!tip] Each question starts fresh
> Claude rereads the note every time. Earlier answers count only because they are saved there.

### 5. Finish
```bash
ctf writeup
ctf writeup --force   # replace an existing draft
```
Set `status` to `done` in the note's properties.

> [!warning] Before publishing
> Check that flags and credentials are gone, and that the machine is retired.

## AI modes
Change `ai` in the note's properties at any time.

| Mode | Behavior |
|---|---|
| `hints` | Nudges and explains; solves only if asked outright |
| `full` | Gives next steps with exact commands |
| `off` | Blocks `ctf ask` and `ctf writeup` |

> [!important] Check the rules
> Use `off` for any event or exam that bans AI.

## Where things live
```text
Security/CTF/<platform>/<name>/
├── <name>.md     main note
├── writeup.md    draft writeup
├── logs/         full command output
└── assets/       screenshots
```
The note shows the last 80 lines of each log. Obsidian hides `.log` files, so open them in Finder or a terminal.

## Settings
Optional, in `~/.ctf/config.json` on the Mac:
```json
{
  "root": "~/obsidian-notes/Security/CTF",
  "ssh_host": "kali",
  "model": "",
  "tail_lines": 80
}
```

## Troubleshooting

| Problem | Fix |
|---|---|
| Kali not reachable | Test `ssh kali`. If the VM's IP changed, update `~/.ssh/config`, then run `ctf use NAME` |
| Target IP changed | Edit `ip` in the note's properties, then run `ctf use NAME` |
| `$IP` is empty or old | Run `ctf use NAME` on the Mac, then press Enter in Kali |
| A log is missing | The command must have finished, and logs over 5 MB are skipped |
| Hotkeys do nothing | Reload the Hammerspoon config and check its Accessibility permission |
| Screenshots are blank or show only the wallpaper | Give Hammerspoon Screen Recording permission |
| Clip has no URL | Allow Hammerspoon to control Chrome in Privacy & Security → Automation |
| `claude failed` | Run `claude` in a terminal and sign in again |
| `zsh: no matches found` | Put quotes around the question |

> [!danger] Treat target output as untrusted
> Logs, web pages and anything `ctf ask` fetches can contain text written to manipulate AI. It can search and fetch the web but can't run commands or edit files. Treat its sources as untrusted, and check any command it suggests before running it.