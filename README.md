# low-bandwidth-app-dev

A skill for AI coding agents that helps applications work on 2G, 3G and unstable networks.

It inspects your project, finds which requirements apply, audits the code, proposes a plan, and can implement changes after your approval. It covers offline use, data sync, retries, duplicate prevention, security and testing, and ends with a compliance report.

The skill itself is written in French.

## Install

Clone this repository, then copy the skill folder into your project. From the root of your project, in PowerShell:

```powershell
git clone https://github.com/brelnosse/low-bandwidth-app-dev.git "$env:TEMP\low-bandwidth-app-dev"
New-Item -ItemType Directory -Force .claude\skills
Copy-Item -Recurse "$env:TEMP\low-bandwidth-app-dev\skills\low-bandwidth-app-dev" .claude\skills\
```

Then ask your agent: "Apply low-bandwidth-app-dev in audit mode".

## Status

Experimental. The report checker was tested with PowerShell 7 on Linux. Not yet tested with Windows PowerShell 5.1 or on a real project.

## License

MIT