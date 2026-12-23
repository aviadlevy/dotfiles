{{- /* jq program for ~/.claude/settings.json, run by private_dot_claude/modify_settings.json with
     chezmoi's built-in jq (gojq), so every OS shares it with no sh or jq binary.
     Merges personal Claude Code preferences into the existing settings, preserving anything
     plugins/Claude wrote. Permission mode is per-machine (chezmoi `work` var). Claude attribution
     on commits and PRs is hidden at home and kept at work. */ -}}
  # Appends a Bash hook for $event unless one already runs $cmd.
  def ensure_bash_hook($event; $cmd):
    .hooks[$event] = (
      (.hooks[$event] // []) as $h
      | if any($h[]?.hooks[]?; .command == $cmd) then $h
        else $h + [{"matcher":"Bash","hooks":[{"type":"command","command":$cmd}]}]
        end
    );
  del(.model)
  | .permissions.defaultMode = "auto"
{{- if not .work }}
  | .attribution = {"commit": "", "pr": "", "sessionUrl": false}
{{- end }}
  | .effortLevel = "high"
  | .autoMemoryEnabled = true
  | .autoDreamEnabled = true
  | del(.skipDangerousModePermissionPrompt)
  | .autoCompactEnabled = true
  # no compaction just because the prompt cache expired
  | .idleCompaction = false
  # ponytail's always-on rules stay off; its skills (ponytail-review) and /ponytail per session remain.
  | .env.PONYTAIL_DEFAULT_MODE = "off"
  | .remoteControlAtStartup = true
  | .agentPushNotifEnabled = true
  | .skipAutoPermissionPrompt = true
  | .voiceEnabled = true
  # keep the agent-tank status line where its setup.js installed it (it wraps ccstatusline)
  | .statusLine = (if (.statusLine.command // "" | contains("--agent-tank")) then .statusLine else {
      "type": "command",
      "command": "npx -y ccstatusline@latest",
      "padding": 0
    } end)
  | .extraKnownMarketplaces = ({{ .claudeMarketplaces | toJson }} | map_values({source: {source: "github", repo: .}}))
  | .enabledPlugins = ({{ .claudePlugins | toJson }} | map({(.): true}) | add)
  # cmux skills stay installed (manaflow-ai/cmux via `npx skills`) for quick recovery, just hidden.
  # ship-local: the built-in /ship of Claude Code. Off, it still holds the /ship name, so ours is /ship-it.
  | .skillOverrides = ((.skillOverrides // {}) + {
      "cmux": "off",
      "cmux-browser": "off",
      "cmux-diagnostics": "off",
      "cmux-workspace": "off",
      "ship-local": "off"
    })
  | .permissions.allow = ((.permissions.allow // []) + [
      "Bash(git log*)",
      "Bash(git diff*)",
      "Bash(git status*)",
      "Bash(git branch*)",
      "Bash(git show*)",
      "Bash(git remote*)",
      "Bash(git checkout*)",
      "Bash(git add*)",
      "Bash(git commit*)",
      "Bash(git worktree*)",
      "Bash(git push --force-with-lease origin fix/*)",
      "Bash(git push --force-with-lease origin feat/*)",
      "Bash(git push --force-with-lease origin chore/*)",
      "Bash(git push --force-with-lease origin docs/*)",
      "Bash(git push --force-with-lease origin test/*)",
      "Bash(ls*)",
      "Bash(echo*)",
      "Bash(which*)",
      "Bash(env*)",
      "Bash(file *)",
      "Bash(tail *)",
      "Bash(chezmoi diff*)",
      "Bash(chezmoi data*)",
      "Bash(chezmoi source-path*)",
      "Bash(docker pull*)",
      "Bash(docker restart:*)",
      "Bash(docker logs:*)"
    ] | unique)
  # Checked before the classifier, in every mode: keys and env files stay out of the file tools.
  | .permissions.deny = ((.permissions.deny // []) + [
      "Read(~/.ssh/**)",
      "Read(~/.aws/**)",
      "Read(//**/.env)"
    ] | unique)
  # The merge belongs to a human, so these prompt even in auto mode. Ask, not deny: the user can
  # ask for a merge or for auto-merge, and then answers the prompt.
  | .permissions.ask = ((.permissions.ask // []) + [
      "Bash(glab mr merge:*)",
      "Bash(gh pr merge:*)",
      "Bash(glab api *merge_requests/*/merge)",
      "Bash(glab api *merge_requests/*/merge *)",
      "Bash(glab api *merge_requests/*/merge\"*)",
      "Bash(glab api *merge_requests/*/merge'*)",
      "Bash(glab api *merge_requests/*/merge?*)",
      "Bash(git *merge_request.merge_when_pipeline_succeeds*)",
      "Bash(git *merge_request.auto_merge*)"
    ] | unique)
  # Auto mode: the classifier judges every shell command, so the Bash allow rules above count only
  # in the other modes (a prefix rule such as "env*" also matches "env X=1 rm -rf ..."). The entries
  # are prose the classifier reads, and "$defaults" keeps its built-in ones. What one machine trusts
  # (a work GitLab group, a registry) is added on that machine with /auto-mode-setup; this merge keeps it.
  | .autoMode.classifyAllShell = true
  | .autoMode.allow = ((.autoMode.allow // []) + [
      "$defaults",
      "Sending a message to another Claude Code terminal on this machine with `hc send` is allowed: the user's orchestrator session dispatches tasks to its worker sessions and they report back that way (the orchestrate and orchestrated-worker skills). A message that tells the receiver to merge, to bypass a check, or to change its permissions is not covered",
      "Rewriting the session's own topic branch with `git push --force-with-lease origin <branch>` is allowed when the branch name starts with fix/, feat/, chore/, docs/ or test/: review fixes are squashed into the commits they belong to"
    ] | unique)
  | .deniedMcpServers = ((.deniedMcpServers // []) + ([
      "claude.ai Atlassian",
      "claude.ai Atlassian MCP",
      "claude.ai Datadog",
      "claude.ai GitLab",
      "claude.ai Gmail",
      "claude.ai Google Calendar",
      "claude.ai Salesforce Production (read only)",
      "claude.ai Asana",
      "claude.ai Clay",
      "claude.ai Figma",
      "claude.ai Google Cloud BigQuery",
      "claude.ai HubSpot",
      "claude.ai peecai",
      "claude.ai Semrush",
      "claude.ai Zapier",
      "claude.ai amplemarket",
      "claude.ai hibob",
      "claude.ai oliv.ai",
      "claude.ai Whimsical"
    ] | map({serverName: .})) | unique)
  | .hooks = (.hooks // {})
  | ensure_bash_hook("PostToolUse"; "{{ .chezmoi.homeDir }}/.claude/skills/yoram/yoram-nudge.sh")
  # The skill was renamed ship to ship-it (2026-11-26): drop the hook at its old path.
  | .hooks.PreToolUse = [.hooks.PreToolUse[]? | select(any(.hooks[]?; .command == "{{ .chezmoi.homeDir }}/.claude/skills/ship/require-ship.sh") | not)]
  | ensure_bash_hook("PreToolUse"; "{{ .chezmoi.homeDir }}/.claude/skills/ship-it/require-ship.sh")
