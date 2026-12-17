XLDR-MAP 1.4.0 — Termux Systems Toolkit
XLDR-MAP is a command-line toolkit for Termux. It combines persistent command
slots, fill-in-the-blank placeholders, SSH administration, process diagnostics,
managed file restoration, local network information, passive public research,
and security checks for systems you own or are authorized to assess.

The installer creates two command names:
- xldr-map — the main command interface.
- evil-wldrm — an alternate entry point for the security inventory and
  authorized-assessment commands.
Both names use the same installed Python program. This release is designed for
Termux on Android; it is not a Windows or desktop-Linux installer.
Authorization and safety: Only connect to, investigate, or scan devices,
accounts, domains, and networks that you own or have explicit permission to
assess. Saved command slots execute normal shell commands with your Termux
user's permissions. Read each command before running it.

Table of contents
- Install
- Quick start
- Saved command slots
- Placeholders
- Process diagnostics and undo
- SSH remote administration
- Local network information
- Public and passive research
- Authorized network assessment
- Web role and permission checks
- Monitoring-process inventory
- Impacket status
- Command reference
- Reports and stored data
- Troubleshooting
- Uninstall
- Features intentionally not included
Install
1. Download and extract xldr-map-termux.zip on your Android device.
2. Open Termux and change into the extracted xldr-map directory. For example,
   if the ZIP was extracted into Downloads:
   cd ~/storage/downloads/xldr-map
   The exact path depends on where your file manager extracted the ZIP. If
   Termux cannot see shared storage yet, run termux-setup-storage and grant
   the requested permission.
3. Run the installer:
   bash install-xldr-map.sh
The installer updates Termux packages, installs the toolkit's base dependencies,
places xldr-map in $PREFIX/bin, and creates the evil-wldrm command link.
It also creates the configuration, backup, and report directories.

Check the installation:
xldr-map --version
xldr-map --help
The installer currently installs these Termux packages:

bash, coreutils, curl, jq, python, openssh, nmap, whois,
dnsutils, iproute2, procps, lsof, and net-tools.
Quick start
Save two commands in one invocation:
xldr-map set update '/pkg update -y/' set tools '/pkg install nmap openssh -y/'
List saved slots:
xldr-map list
Run both saved commands in order:
xldr-map ~update ~tools
Save and run a command with a placeholder:
xldr-map set greet '/echo Hello {name}/'
xldr-map ~greet -{name} "Taylor Morgan"
Inspect the process with the highest CPU usage visible to Termux:
xldr-map --w
Show local network interfaces and listening ports:
xldr-map -I -l
Saved command slots
Save one command
Use this format:
xldr-map set NAME /COMMAND/
Example:
xldr-map set update '/pkg update -y/'
xldr-map set install-nmap '/pkg install nmap -y/'
Save multiple commands at once
Place another set NAME /COMMAND/ after the previous one:
xldr-map set Circle '/echo like/' set Square '/echo this/' set Triangle '/echo shapes/'
A slot name may contain letters, numbers, underscores, or hyphens, and must
start with a letter or number. Names are not case-sensitive in any special way;
use the exact spelling you saved.
Run saved commands
Prefix each saved slot name with ~:
xldr-map ~Circle
xldr-map ~Circle ~Square ~Triangle
Commands run from left to right in one Bash session. This means shell variables,
functions, and the current working directory can carry from one slot to the
next. XLDR-MAP stops the sequence when a command returns a non-zero exit status.
List and remove slots
xldr-map list
xldr-map remove Circle
Saving a slot with an existing name replaces the previous command stored under
that name. Removing a slot does not undo actions that the saved command already
performed.
Quoting and shell syntax
The / characters mark the start and end of the saved command. They are not
part of the command itself. Quote the slash-delimited command when it contains
shell syntax that your current Termux shell might otherwise interpret, such as
$VARIABLE, ;, &&, |, *, or >:
xldr-map set report '/echo "Home is $HOME"; uptime; df -h/'
The saved command is trusted shell code. Quoting placeholder values protects
the supplied values from being interpreted as extra shell syntax, but it does
not make an unsafe saved command safe. Review saved commands before running
with xldr-map list.
Fill-in-the-blank placeholders
A saved command can contain named values in curly braces. Supply those values
when running the slot by using -{placeholder} VALUE.
One placeholder
xldr-map set frog '/ssh -p {p} {login}/'
xldr-map ~frog -{p} 2222 -{login} user@192.168.1.50
Multiple placeholders
xldr-map set greet '/echo Hello {name}, welcome to {project}/'
xldr-map ~greet -{name} "Taylor Morgan" -{project} XLDR-MAP
Share values across several slots
xldr-map set say-name '/echo Name: {name}/' set say-project '/echo Project: {project}/'
xldr-map ~say-name ~say-project -{name} Taylor -{project} Lab
The same placeholder name uses the same value in every selected slot during
that invocation. If a value is omitted in an interactive terminal, XLDR-MAP
prompts for it. In non-interactive use, every required value must be supplied
on the command line.

Use quotes around values containing spaces:
xldr-map ~greet -{name} "Taylor Morgan" -{project} "Home Lab"
Placeholder values are shell-quoted before substitution, so characters inside
a supplied value are treated as data rather than additional shell commands.
For predictable results, use placeholders as complete command arguments, such
as ssh -p {port} or echo {name}.
Process diagnostics and undo
--w — inspect a process
xldr-map --w
xldr-map --w 1234
xldr-map --w chrome
- With no argument, XLDR-MAP selects the process with the highest CPU usage
  among processes visible to the current Termux user.
- A numeric argument selects that process ID (PID).
- A text argument searches visible process names and command lines.
The report can include the process name, PID, CPU snapshot, executable path,
command line, working directory, user ID, visible open file descriptors,
visible TCP/UDP connections, and available recent Android log evidence.

Android restricts access to some processes and files. CPU is a snapshot, not a
historical graph, and the command cannot guarantee the root cause of every
freeze or slowdown. It does not accept a screenshot as input.
delete and --u — managed file restore
xldr-map delete ~/Downloads/old-project
xldr-map --u
delete backs up a file or directory into XLDR-MAP's undo area before removing
the original. --u restores the most recent item recorded by this managed
delete feature. It refuses to overwrite a destination that already exists.

This is not a universal terminal undo. It cannot reverse arbitrary shell
commands, package installations, changes made by other apps, or Android system
settings. It only restores items deleted through xldr-map delete when the
backup still exists.
SSH remote administration
XLDR-MAP can remember an SSH target, port, and username. It never asks for or
stores the SSH password; OpenSSH handles password or key authentication.
Save connection details
xldr-map -i 192.168.1.50 -p 22 -u admin
Connect using the saved details
xldr-map -i -p -ss
Connect directly
xldr-map -i 192.168.1.50 -p 22 -u admin -ss
The remote computer must have an SSH server installed and running, the network
must allow the connection, and the account must be authorized. Both devices
usually need to be on the same LAN or connected through a properly configured
VPN/private network. A normal iPhone does not provide an SSH server by default;
installing an SSH client on Termux does not make the iPhone itself an SSH host.

Use SSH only on computers you own or administer. Do not place passwords,
private keys, or API tokens in saved command slots.
Local network information
-I — interfaces and routes
xldr-map -I
Displays local network interfaces, assigned addresses, and routes using the
ip utility.
-l — local listening ports
xldr-map -l
Displays listening TCP/UDP ports using ss, or netstat if ss is unavailable.
These are ports visible from the Termux environment, not a complete inventory
of every Android service.
Public and passive research
Use these functions for your own identifiers, domains, and assets you are
permitted to review. Public search results can be incomplete, stale, or refer to
someone else with a similar identifier.
--os — public username/email search
xldr-map -u myusername --os
xldr-map -e me@example.com --os
xldr-map -u myusername -e me@example.com --os
Searches public search-engine results for the supplied username and/or email.
For an email address, it also offers to open the official Have I Been Pwned
consumer lookup page for a manual check. XLDR-MAP does not query private breach
databases, collect email passwords, or automatically retrieve a breach report.
-sL — Sherlock public profile search
xldr-map -u myusername -sL
Runs Sherlock if it is installed. Sherlock is an optional third-party tool and
must be installed separately. Public profile matches do not prove that profiles
belong to the same person.

Optional installation, if you choose to use Sherlock:
python -m pip install --user pipx
python -m pipx ensurepath
pipx install sherlock-project
You may need to reopen Termux after changing PATH.
-g — approximate public IP network information
xldr-map -i 8.8.8.8 -g
Queries a public IP information provider for approximate country, region, city,
ISP, organization, and ASN information. It accepts globally routable IP
addresses only. This is network-level geolocation, not a person's precise
location or a device's live GPS location.
-d — passive domain research
xldr-map -d example.com
Collects publicly available information where the required tools/providers are
available:
- WHOIS registration information.
- DNS A, AAAA, MX, NS, and TXT records.
- Public Certificate Transparency names from crt.sh.
This is passive research. It does not crawl the website, exploit endpoints, or
perform an active web vulnerability scan. Some results may be unavailable due
to provider limits or network restrictions.
Authorized network assessment
Only add systems covered by your authorization. The allowlist is a guardrail,
not proof of permission.
Manage the scope allowlist
evil-wldrm scope add 192.168.1.50
evil-wldrm scope add 192.168.1.0/24
evil-wldrm scope add staging.example.com
evil-wldrm scope list
The scope file accepts individual IP addresses, CIDR ranges, and hostnames.
Entries are stored in ~/.config/xldr-map/scope.txt. There is no built-in
scope remove command in this release; edit that file to remove an entry.
-sG — scope-enforced TCP scan
evil-wldrm -sG --target 192.168.1.50 --ports 22,80,443
evil-wldrm -sG --target staging.example.com --ports 80,443
The scanner checks the target against the saved scope before launching Nmap.
It performs a TCP connect scan only, at a limited rate (up to 10 packets per
second), and allows at most 256 selected ports per run. The default ports are
22, 80, and 443 if --ports is omitted.

Port formats include comma-separated values and ranges:
evil-wldrm -sG --target 192.168.1.50 --ports 22,80,443
evil-wldrm -sG --target 192.168.1.50 --ports 20-25,80,443
The scope check blocks a target if its hostname/IP resolution is not covered
by the allowlist. A successful scan only reports the limited TCP port
information provided by Nmap; it is not a full vulnerability assessment.
-n — private-LAN service inventory
xldr-map -i 192.168.1.50 -n
This is separate from -sG. It accepts only a literal private LAN IP address,
asks you to type AUTHORIZED, and uses Nmap to inspect the top 100 TCP ports
with light service-version detection. It does not use the scope.txt allowlist,
so the explicit authorization confirmation is required each time.
Web role and permission checks
-aU — configured GET authorization matrix
The role checker sends read-only HTTP GET requests to paths you list in a JSON
configuration. It does not automatically crawl a web application or click
buttons.
1. Copy authz-sample.json to a working file.
2. Change base_url and authorized_origin to the exact HTTPS origin of your
   authorized test application.
3. Define test roles and optionally set the environment-variable name holding
   each role's Bearer token.
4. List endpoint paths and the roles allowed to access each path.
5. Run the test.
Example configuration:
{
  "base_url": "https://staging.example.com",
  "authorized_origin": "https://staging.example.com",
  "roles": {
    "guest": {},
    "standard": {"token_env": "XLDR_STANDARD_TOKEN"},
    "manager": {"token_env": "XLDR_MANAGER_TOKEN"}
  },
  "checks": [
    {"path": "/api/profile", "allowed_roles": ["standard", "manager"]},
    {"path": "/api/admin/users", "allowed_roles": ["manager"]}
  ]
}
Set test-account tokens in the current Termux session:
export XLDR_STANDARD_TOKEN='token-for-your-standard-test-account'
export XLDR_MANAGER_TOKEN='token-for-your-manager-test-account'
Run the checks:
evil-wldrm -aU --config ./authz-sample.json
The configuration's base_url must match authorized_origin exactly. HTTPS
is required for remote hosts; HTTP is allowed only for localhost test labs.
Endpoints must be relative paths beginning with /. The tool does not follow
redirects to another origin.

A response from HTTP 200 through 399 is treated as accessible. If a role that
is not listed in allowed_roles receives such a response, XLDR-MAP reports a
possible access-control issue. HTTP status alone cannot prove a security
bug: review response bodies and application behavior manually. The test uses
GET requests only and does not submit forms or modify data.
Monitoring-process inventory
-b — read-only process-name inventory
evil-wldrm -b
evil-wldrm -b chrome
Lists visible running processes whose names or command lines match a set of
monitoring/security-related keywords. An optional process name or PID identifies
the process you want to view alongside the inventory.

This is name-based detection only. It cannot determine whether an agent has
installed hooks inside another program, prove that a process is actively
monitoring an application, or pause/disable security software. It makes no
changes to process state or security configuration.
Impacket status
xldr-map -P
Checks whether the Python Impacket package and a small list of Impacket command
wrappers are installed. This is an installation-status check only; this release
does not execute arbitrary Impacket network commands.
Command reference
Command / option	What it does
xldr-map or xldr-map --help	Display help.
xldr-map --version	Display the version.
xldr-map set NAME /COMMAND/	Save or replace a command slot.
xldr-map set A /.../ set B /.../	Save multiple slots in one invocation.
xldr-map ~NAME [~NAME ...]	Execute saved slots in order.
xldr-map ~NAME -{value} INPUT	Supply a placeholder value.
xldr-map list	List saved command slots.
xldr-map remove NAME	Remove a saved slot.
xldr-map --w [PID|program]	Inspect a visible process.
xldr-map delete PATH	Back up and delete a file/directory.
xldr-map --u	Restore the latest managed deletion.
xldr-map -i HOST -p PORT -u USER	Save SSH target details.
xldr-map -ss	Connect using saved SSH details.
xldr-map -I	Display local interfaces and routes.
xldr-map -l	Display local listening ports.
xldr-map -u USER --os	Search public pages for a username.
xldr-map -e EMAIL --os	Search public pages and offer manual HIBP lookup.
xldr-map -sL -u USER	Run optional Sherlock profile search.
xldr-map -i PUBLIC_IP -g	Look up approximate public IP network data.
xldr-map -d DOMAIN	Perform passive WHOIS/DNS/certificate research.
xldr-map -i PRIVATE_IP -n	Confirm and run a private-LAN top-100 TCP scan.
evil-wldrm scope add HOST_OR_CIDR	Add an authorized target to the scope list.
evil-wldrm scope list	Show the scope list.
evil-wldrm -sG --target HOST --ports PORTS	Run a scope-enforced TCP connect scan.
evil-wldrm -aU --config FILE	Run configured role-based GET checks.
evil-wldrm -b [PID|program]	Show read-only monitoring-process candidates.
xldr-map -P	Check Impacket installation status.
Reports and stored data
XLDR-MAP keeps its data in your Termux home directory:
Location	Contents
~/.config/xldr-map/state.json	Saved command slots and managed-undo history.
~/.config/xldr-map/last-target.json	Saved SSH host, port, and username (no password).
~/.config/xldr-map/scope.txt	Authorized IP, CIDR, and hostname entries.
~/.local/share/xldr-map/undo/	Backups created by xldr-map delete.
~/xldr-map-reports/	Run logs and Nmap output files.
Some command families create a report for the current run; saved-slot execution
and basic local process/undo commands are not universal audit logging. Reports
may contain hostnames, usernames, public lookup results, and command output.
Protect them as you would other diagnostic records. SSH passwords and private
keys are not recorded by XLDR-MAP.
Troubleshooting
xldr-map: command not found

Close and reopen Termux. Check that $PREFIX/bin is on PATH, then run:
echo "$PATH"
ls -l "$PREFIX/bin/xldr-map" "$PREFIX/bin/evil-wldrm"
A package or tool is missing

Install the missing Termux package, for example:
pkg install openssh nmap whois dnsutils iproute2 procps lsof
Sherlock and Impacket are optional Python tools and are not installed by the
main installer.

SSH connection fails

Check the host, port, username, Wi-Fi/VPN routing, remote SSH-server status,
firewall rules, and account permissions. A username and password alone are not
enough if the destination computer does not run an SSH server.

A process or open file is not visible

Android's application sandbox and /proc permissions can hide information.
This is an operating-system permission limit, not necessarily an XLDR-MAP error.

A scoped scan is blocked

Review the allowlist:
evil-wldrm scope list
Add only the exact host, IP, or network range included in your authorization.
The scanner also needs Nmap installed.

A placeholder is missing

Supply it after the saved slot reference:
xldr-map ~frog -{p} 2222
Use quotes for values containing spaces. In non-interactive execution, every
placeholder must be provided explicitly.
Uninstall
To remove only the installed command files while keeping your saved slots,
scope, backups, and reports:
rm -f "$PREFIX/bin/xldr-map" "$PREFIX/bin/evil-wldrm"
To remove all XLDR-MAP data as well, first decide whether you need any saved
commands, target details, scope entries, backups, or reports. The following is
irreversible:
rm -rf ~/.config/xldr-map ~/.local/share/xldr-map ~/xldr-map-reports
Features intentionally not included
This release does not provide automated online password guessing (Hydra),
credential cracking (Hashcat), security-agent disabling, monitoring-hook
bypass, stealth payload execution, or arbitrary Impacket command execution.
The legacy flags -hY, -hC, -f, --hashes, and --hash-mode are not
implemented as active tools. Use approved account recovery, defensive password
audit methods, and your organization's authorized security procedures.


    To pick up a draggable item, press the space bar.
    While dragging, use the arrow keys to move the item.
    Press space again to drop the item in its new position, or press escape to cancel.
