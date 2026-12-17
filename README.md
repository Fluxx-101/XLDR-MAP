xldr-map
xldr-map is a cross-platform command-line toolkit for public digital-footprint research and authorized security administration. It brings username and email searches, passive domain intelligence, IP information, local network visibility, SSH connections, and selected security utilities into one Bash command.
Current release: 1.4.0 · Platforms: Termux, Ubuntu, Kali Linux, and other Linux distributions.

xldr-map
xldr-map is a cross-platform command-line toolkit for public digital-footprint research and authorized security administration. It brings username and email searches, passive domain intelligence, IP information, local network visibility, SSH connections, and selected security utilities into one Bash command.
Current release: 1.4.0 · Platforms: Termux, Ubuntu, Kali Linux, and other Linux distributions.

Features
- Online footprint research: search public web results for a username and/or email address.
- Username discovery: optionally run Sherlock to check public profile URLs.
- Email breach notifications: optionally query Have I Been Pwned when you provide your own API key.
- Domain intelligence: WHOIS, DNS records, and public certificate-transparency names.
- IP information: approximate network-level geolocation for a public IP address.
- Local network visibility: show local interfaces, routes, and listening ports.
- Authorized network checks: Nmap scan for a private LAN target.
- Remote administration: launch the system OpenSSH client with saved host, port, and username settings.
- Security utilities: invoke Hydra for a private lab target, Hashcat for local hash audits, and supported Impacket command-line tools.
- Organized reports: timestamped run logs are stored in ~/xldr-map-reports/.
Search results are leads, not proof that a profile or record belongs to a particular person. xldr-map does not access private accounts, and it does not claim to inventory the entire web or dark web.
Supported platforms
The same portable Bash source is used on all supported platforms. The platform installers below install common dependencies and place the command on your PATH.
Platform	Installer	Package manager
Android / Termux	install-termux.sh	pkg
Ubuntu	install-ubuntu.sh	apt
Kali Linux	install-kali.sh	apt
Other Linux	install-linux.sh	apt, dnf, or pacman
Installation
Download or clone this repository, then run the matching installer from the project directory. Keep xldr-map and the installer scripts together.
Termux
pkg update -y && pkg upgrade -y
pkg install -y git

git clone https://github.com/Fluxx-101/xldr-map.git
cd xldr-map
chmod +x xldr-map install-termux.sh install-xldr-map.sh
./install-termux.sh
If you downloaded a ZIP instead of cloning, extract it, cd into the extracted project directory, and run ./install-termux.sh.
Ubuntu
sudo apt-get update && sudo apt-get install -y git
git clone https://github.com/Fluxx-101/xldr-map.git
cd xldr-map
chmod +x xldr-map install-ubuntu.sh install-xldr-map.sh
./install-ubuntu.sh
The installer uses sudo when needed. For a per-user installation without system-wide permissions, run the common installer directly:
./install-xldr-map.sh
That installs to ~/.local/bin. Add it to your Bash PATH if it is not already there:
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
Kali Linux
sudo apt-get update && sudo apt-get install -y git
git clone https://github.com/Fluxx-101/xldr-map.git
cd xldr-map
chmod +x xldr-map install-kali.sh install-xldr-map.sh
./install-kali.sh
Other Linux distributions
The generic installer detects APT, DNF, or Pacman:
# Install Git with your distro's package manager if it is not already present.
git clone https://github.com/Fluxx-101/xldr-map.git
cd xldr-map
chmod +x xldr-map install-linux.sh install-xldr-map.sh
./install-linux.sh
The generic installer installs the core dependencies. Optional security tools such as Hydra and Hashcat can be installed separately using your distribution's package manager.
Quick start
Check the installed version and available options:
xldr-map --version
xldr-map --help
Search public web results for a username and email address:
xldr-map -u myusername -e me@example.com --os
Search a username only:
xldr-map -u myusername --os
Run Sherlock directly through the wrapper, if installed:
xldr-map -u myusername -sL
Look up a domain's public registration, DNS, and certificate-transparency information:
xldr-map -d example.com
Look up approximate network location for a public IP:
xldr-map -i 1.1.1.1 -g
Show local interfaces, routes, and listening ports:
xldr-map -I
xldr-map -l
Saved SSH session
Save a host, port, and username:
xldr-map -i bandit.labs.overthewire.org -p 2220 -u bandit0
Connect using the saved values:
xldr-map -ss -i -p
Or connect in one command:
xldr-map -i bandit.labs.overthewire.org -p 2220 -u bandit0 -ss
The wrapper launches the normal system OpenSSH client. Password and key authentication are handled by SSH itself. A username-only OSINT lookup does not overwrite your saved SSH session; update the saved session by supplying -i or -p with the username you want remembered.
Optional tools
Optional tools are not required for the core online-footprint and passive domain features. Install them using your system package manager or Python tool manager.
Sherlock
On Linux distributions with pipx:
pipx install sherlock-project
pipx ensurepath
Restart the shell if your PATH changed. In Termux, install Sherlock using a Python installation method supported by your Termux environment.
Impacket
On Linux distributions with pipx:
pipx install impacket
pipx ensurepath
xldr-map can check for the supported command-line tools and pass normal arguments to an installed supported utility:
xldr-map -P
xldr-map -P smbclient -- -h
Hydra
Hydra is optional and intended here for authorized private lab systems. The wrapper requires a private IP target, one username, a wordlist, and an explicit authorization confirmation:
xldr-map -i 192.168.1.25 -p 22 -u labuser -f ./lab-wordlist.txt -hY
Install Hydra using your distribution package manager. Availability on Termux varies by repository and device.
Hashcat
Hashcat is used for local hash audits. Supply a hash file, a mode, and a wordlist:
xldr-map -hC --hashes ./my-hashes.txt --hash-mode 0 -f ./my-wordlist.txt
Hashcat support depends on the platform and available compute backend. Install it using your distribution package manager; Android/Termux support may be limited.
Have I Been Pwned API (optional)
The email breach lookup requires an API key issued by Have I Been Pwned. Set it in the environment before running xldr-map:
export HIBP_API_KEY='YOUR_API_KEY'
xldr-map -u myusername -e me@example.com --os
Do not commit API keys, personal identifiers, or generated reports to a public repository.
Command reference
Option	Description
-u USERNAME	Username for OSINT, Sherlock, SSH, or lab actions
-w USERNAME	Legacy alias for -u
-e EMAIL	Email address for public search and optional breach lookup
--os	Run online-footprint searches for the supplied username/email
-sL	Run Sherlock for a username
-i [IP/HOST]	Set target; without a value, reuse saved target
-p [PORT]	Set port; without a value, reuse saved port
-ss	Start an interactive SSH connection
-d DOMAIN	Passive WHOIS, DNS, and certificate-transparency lookup
-g	Approximate IP geolocation for the target set with -i
-I	Show local interfaces and routes
-l	Show listening ports on this device
-n	Nmap scan of an authorized private LAN IP
-hY	Hydra run for a private lab IP; asks for authorization confirmation
-hC	Hashcat local hash audit
-P	Check Impacket installation
-P TOOL -- ARGS	Run a supported installed Impacket utility
-f FILE	Wordlist path for supported lab/hash actions
--hashes FILE	Local hash file for Hashcat
--hash-mode MODE	Hashcat hash mode
--service NAME	Hydra service module; defaults to ssh
-h, --help	Show help
--version	Show version
Reports and privacy
- Run logs are stored in ~/xldr-map-reports/.
- Reports can include usernames, email addresses, target hosts, and public search results. Treat them as private data.
- Search providers receive the identifier included in each query.
- IP geolocation is an approximation of the network endpoint, not a person's precise physical location.
- Review public profile matches manually; usernames can be reused by unrelated people.
Authorization
Only investigate identifiers you are entitled to research. Only connect to systems you own or are authorized to administer. Network scans, authentication testing, and Impacket commands should be used only in systems and labs where you have explicit permission.
Troubleshooting
- xldr-map: command not found: confirm the install directory is on PATH. For a user install, add ~/.local/bin to PATH as shown above. In Termux the destination is $PREFIX/bin.
- Python 3 is required: install Python 3 with the platform package manager.
- Sherlock/Impacket not found: install the optional tool and ensure ~/.local/bin is on PATH.
- Hashcat does not run: check that the package is available for your platform and that a supported compute backend is configured.
- Search results are empty: public search providers can throttle requests or change their HTML. Try again later and treat manual search links as a fallback.
Project layout
xldr-map/
├── xldr-map                 # Portable Bash CLI (raw source)
├── install-xldr-map.sh      # Common installer
├── install-termux.sh        # Termux dependencies + install
├── install-ubuntu.sh        # Ubuntu dependencies + install
├── install-kali.sh          # Kali dependencies + install
├── install-linux.sh         # APT / DNF / Pacman helper
└── README.md
License
Choose and add a license before publishing or redistributing this project. Until a license is added, all rights remain with the copyright holder.

# Installation

Choose your operating system below and follow the corresponding installation instructions.

## 1. Termux

**Requirements:** Termux and an internet connection.

### Installation

```bash
pkg update -y && pkg upgrade -y

pkg install git -y

git clone https://github.com/Fluxx-101/xldr-map.git

cd xldr-map

chmod +x xldr-map *.sh

./install-termux.sh

cd ~
```

### Launch

```bash
xldr-map --help
```

---

## 2. Kali Linux

**Requirements:** Kali Linux, sudo privileges, and an internet connection.

### Installation

```bash
sudo apt update

sudo apt install git -y

git clone https://github.com/Fluxx-101/xldr-map.git

cd xldr-map

chmod +x xldr-map *.sh

./install-kali.sh

cd ~
```

### Launch

```bash
xldr-map --help
```

---

## 3. Ubuntu

**Requirements:** Ubuntu, sudo privileges, and an internet connection.

### Installation

```bash
sudo apt update

sudo apt install git -y

git clone https://github.com/Fluxx-101/xldr-map.git

cd xldr-map

chmod +x xldr-map *.sh

./install-ubuntu.sh

cd ~
```

### Launch

```bash
xldr-map --help
```

---

## 4. Other Linux Distributions

**Supported package managers:** APT, DNF, and Pacman.

### Installation

```bash
git clone https://github.com/Fluxx-101/xldr-map.git

cd xldr-map

chmod +x xldr-map *.sh

./install-linux.sh

cd ~
```

### Launch

```bash
xldr-map --help
```

---

## Verify Installation

After installing, check the installed version:

```bash
xldr-map --version
```

Display all available commands:

```bash
xldr-map --help
```

## Updating xldr-map

To download the latest repository version:

```bash
cd ~/xldr-map

git pull origin main

chmod +x xldr-map *.sh
```

Run the appropriate installer again for your operating system.

## Troubleshooting

**Command not found**

Make sure the installation directory is included in your PATH.

For Linux:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

For Termux:

```bash
export PATH="$PREFIX/bin:$PATH"
```

**Permission denied**

```bash
chmod +x xldr-map *.sh
```

**Installation verification**

```bash
bash -n xldr-map

for f in *.sh; do
    bash -n "$f" || exit 1
done
```

---


Features
- Online footprint research: search public web results for a username and/or email address.
- Username discovery: optionally run Sherlock to check public profile URLs.
- Email breach notifications: optionally query Have I Been Pwned when you provide your own API key.
- Domain intelligence: WHOIS, DNS records, and public certificate-transparency names.
- IP information: approximate network-level geolocation for a public IP address.
- Local network visibility: show local interfaces, routes, and listening ports.
- Authorized network checks: Nmap scan for a private LAN target.
- Remote administration: launch the system OpenSSH client with saved host, port, and username settings.
- Security utilities: invoke Hydra for a private lab target, Hashcat for local hash audits, and supported Impacket command-line tools.
- Organized reports: timestamped run logs are stored in ~/xldr-map-reports/.
Search results are leads, not proof that a profile or record belongs to a particular person. xldr-map does not access private accounts, and it does not claim to inventory the entire web or dark web.
Supported platforms
The same portable Bash source is used on all supported platforms. The platform installers below install common dependencies and place the command on your PATH.
Platform	Installer	Package manager
Android / Termux	install-termux.sh	pkg
Ubuntu	install-ubuntu.sh	apt
Kali Linux	install-kali.sh	apt
Other Linux	install-linux.sh	apt, dnf, or pacman
Installation
Download or clone this repository, then run the matching installer from the project directory. Keep xldr-map and the installer scripts together.
xldr-map --help
Search public web results for a username and email address:
xldr-map -u myusername -e me@example.com --os
Search a username only:
xldr-map -u myusername --os
Run Sherlock directly through the wrapper, if installed:
xldr-map -u myusername -sL
Look up a domain's public registration, DNS, and certificate-transparency information:
xldr-map -d example.com
Look up approximate network location for a public IP:
xldr-map -i 1.1.1.1 -g
Show local interfaces, routes, and listening ports:
xldr-map -I
xldr-map -l
Saved SSH session
Save a host, port, and username:
xldr-map -i bandit.labs.overthewire.org -p 2220 -u bandit0
Connect using the saved values:
xldr-map -ss -i -p
Or connect in one command:
xldr-map -i bandit.labs.overthewire.org -p 2220 -u bandit0 -ss
The wrapper launches the normal system OpenSSH client. Password and key authentication are handled by SSH itself. A username-only OSINT lookup does not overwrite your saved SSH session; update the saved session by supplying -i or -p with the username you want remembered.
Optional tools
Optional tools are not required for the core online-footprint and passive domain features. Install them using your system package manager or Python tool manager.
Sherlock
On Linux distributions with pipx:
pipx install sherlock-project
pipx ensurepath
Restart the shell if your PATH changed. In Termux, install Sherlock using a Python installation method supported by your Termux environment.
Impacket
On Linux distributions with pipx:
pipx install impacket
pipx ensurepath
xldr-map can check for the supported command-line tools and pass normal arguments to an installed supported utility:
xldr-map -P
xldr-map -P smbclient -- -h
Hydra
Hydra is optional and intended here for authorized private lab systems. The wrapper requires a private IP target, one username, a wordlist, and an explicit authorization confirmation:
xldr-map -i 192.168.1.25 -p 22 -u labuser -f ./lab-wordlist.txt -hY
Install Hydra using your distribution package manager. Availability on Termux varies by repository and device.
Hashcat
Hashcat is used for local hash audits. Supply a hash file, a mode, and a wordlist:
xldr-map -hC --hashes ./my-hashes.txt --hash-mode 0 -f ./my-wordlist.txt
Hashcat support depends on the platform and available compute backend. Install it using your distribution package manager; Android/Termux support may be limited.
Have I Been Pwned API (optional)
The email breach lookup requires an API key issued by Have I Been Pwned. Set it in the environment before running xldr-map:
export HIBP_API_KEY='YOUR_API_KEY'
xldr-map -u myusername -e me@example.com --os
Do not commit API keys, personal identifiers, or generated reports to a public repository.
Command reference
Option	Description
-u USERNAME	Username for OSINT, Sherlock, SSH, or lab actions
-w USERNAME	Legacy alias for -u
-e EMAIL	Email address for public search and optional breach lookup
--os	Run online-footprint searches for the supplied username/email
-sL	Run Sherlock for a username
-i [IP/HOST]	Set target; without a value, reuse saved target
-p [PORT]	Set port; without a value, reuse saved port
-ss	Start an interactive SSH connection
-d DOMAIN	Passive WHOIS, DNS, and certificate-transparency lookup
-g	Approximate IP geolocation for the target set with -i
-I	Show local interfaces and routes
-l	Show listening ports on this device
-n	Nmap scan of an authorized private LAN IP
-hY	Hydra run for a private lab IP; asks for authorization confirmation
-hC	Hashcat local hash audit
-P	Check Impacket installation
-P TOOL -- ARGS	Run a supported installed Impacket utility
-f FILE	Wordlist path for supported lab/hash actions
--hashes FILE	Local hash file for Hashcat
--hash-mode MODE	Hashcat hash mode
--service NAME	Hydra service module; defaults to ssh
-h, --help	Show help
--version	Show version
Reports and privacy
- Run logs are stored in ~/xldr-map-reports/.
- Reports can include usernames, email addresses, target hosts, and public search results. Treat them as private data.
- Search providers receive the identifier included in each query.
- IP geolocation is an approximation of the network endpoint, not a person's precise physical location.
- Review public profile matches manually; usernames can be reused by unrelated people.
Authorization
Only investigate identifiers you are entitled to research. Only connect to systems you own or are authorized to administer. Network scans, authentication testing, and Impacket commands should be used only in systems and labs where you have explicit permission.
Troubleshooting
- xldr-map: command not found: confirm the install directory is on PATH. For a user install, add ~/.local/bin to PATH as shown above. In Termux the destination is $PREFIX/bin.
- Python 3 is required: install Python 3 with the platform package manager.
- Sherlock/Impacket not found: install the optional tool and ensure ~/.local/bin is on PATH.
- Hashcat does not run: check that the package is available for your platform and that a supported compute backend is configured.
- Search results are empty: public search providers can throttle requests or change their HTML. Try again later and treat manual search links as a fallback.
Project layout
xldr-map/
├── xldr-map                 # Portable Bash CLI (raw source)
├── install-xldr-map.sh      # Common installer
├── install-termux.sh        # Termux dependencies + install
├── install-ubuntu.sh        # Ubuntu dependencies + install
├── install-kali.sh          # Kali dependencies + install
├── install-linux.sh         # APT / DNF / Pacman helper
└── README.md
License
Choose and add a license before publishing or redistributing this project. Until a license is added, all rights remain with the copyright holder.
