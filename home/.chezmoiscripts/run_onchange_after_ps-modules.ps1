# Installs the PowerShell Gallery modules the profile loads (reruns when this list changes):
# PSFzf (fzf key bindings for PSReadLine), git-aliases (oh-my-zsh's git plugin aliases: gco, gst, ...)
# and CompletionPredictor (completion-based suggestions, like zsh-autosuggestions' completion strategy).
$ErrorActionPreference = 'Stop'
foreach ($module in 'PSFzf', 'git-aliases', 'CompletionPredictor') {
	if (-not (Get-Module -ListAvailable $module)) { Install-Module $module -Scope CurrentUser -Force }
}
