# Puts fnm's default node on PATH by its real folder when fnm's own links can't be used. fnm reaches
# node through junctions (the default alias, a per-shell link), and Windows refuses to traverse a
# junction that a non-admin process created wherever RedirectionGuard applies, e.g. over SSH
# ("untrusted mount point", https://github.com/Schniz/fnm/issues/1612). Reading where a link points
# is still allowed, so this follows the alias links down to the version folder.
if (-not ($env:FNM_MULTISHELL_PATH -and (Test-Path -LiteralPath "$env:FNM_MULTISHELL_PATH\node.exe"))) {
  $nodeDir = Join-Path $(if ($env:FNM_DIR) { $env:FNM_DIR } else { "$env:APPDATA\fnm" }) 'aliases\default'
  for ($hop = 0; $hop -lt 5 -and (Get-Item -LiteralPath $nodeDir -Force -ErrorAction SilentlyContinue).LinkType; $hop++) {
    $nodeDir = @((Get-Item -LiteralPath $nodeDir -Force).Target)[0]
  }
  if (Test-Path -LiteralPath "$nodeDir\node.exe") { $env:Path = "$nodeDir;$env:Path" }
  Remove-Variable nodeDir, hop
}
