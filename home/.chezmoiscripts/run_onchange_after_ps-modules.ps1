# Installs the PowerShell Gallery modules the profile loads (reruns when this list changes):
# PSFzf (fzf key bindings for PSReadLine) and git-aliases (oh-my-zsh's git plugin aliases: gco, gst, ...).
$ErrorActionPreference = 'Stop'
foreach ($module in 'PSFzf', 'git-aliases') {
	if (-not (Get-Module -ListAvailable $module)) { Install-Module $module -Scope CurrentUser -Force }
}
