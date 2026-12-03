# NixOS Configuration — Agent Instructions

## Project

This is a NixOS flake configuration for two machines:

- stem: desktop PC
- fluff: laptop

Both machines are actively used and must remain functional.

The user communicates in Russian. Explain changes in Russian.
Keep code, Nix option names, and technical terminology in their original form.

## Architecture

- flake.nix: defines the stem and fluff NixOS configurations.
- hosts/stem/default.nix: desktop-specific configuration.
- hosts/fluff/default.nix: laptop-specific configuration.
- modules/core/default.nix: entry point for shared system modules.
- modules/core/user.nix: integrates Home Manager.
- modules/home/default.nix: entry point for Home Manager modules.
- modules/home/noctalia.nix: Noctalia shell configuration.
- modules/home/hyprland/: Hyprland configuration.
- modules/home/ghostty/ghostty.nix: Ghostty configuration.
- modules/home/gtk.nix: GTK appearance.

Home Manager is already integrated in modules/core/user.nix.
Do not add a second Home Manager integration.

Home Manager receives the host argument through extraSpecialArgs.

The roseFrost flag is enabled for both stem and fluff.
Noctalia is conditionally imported using roseFrost.

## Working Rules

1. Preserve functionality on both stem and fluff.
2. Before editing shared modules, consider the impact on both hosts.
3. For host-specific changes, use existing host-specific configuration or conditions.
4. Never invent file contents or import relationships.
5. Inspect relevant files before proposing changes.
6. Prefer small, focused edits.
7. Preserve existing behavior unless a change is requested.
8. Do not overwrite unrelated uncommitted changes.
9. Do not modify hardware configurations, bootloaders, partitions, or security settings without explicit permission.
10. Explain significant changes and their consequences.
11. Do not claim a build or test succeeded unless it actually ran successfully.

## Validation

For Nix files, check syntax using:

nix-instantiate --parse FILE

Before applying system-wide changes, validate the affected configuration.

Relevant build targets:

nix build --no-link .#nixosConfigurations.stem.config.system.build.toplevel
nix build --no-link .#nixosConfigurations.fluff.config.system.build.toplevel

Do not run nixos-rebuild switch automatically.

## Workflow

1. Understand the user's goal.
2. Locate and inspect relevant files.
3. Explain the planned changes when the scope is significant.
4. Make the smallest necessary edits.
5. Review the diff.
6. Validate changes.
7. Report what changed, what was tested, and any remaining risks.

## Verification after edits

- After editing Nix or Lua configuration, review the exact changed lines.
- After editing Nix files, run ~/.local/bin/nix-ai-check using the shell tool.
- Always show the relevant git diff after modifying files.
- If verification fails, report the error and do not claim success.
- For Lua files, use luac -p if available. If unavailable, state that Lua syntax was not compiler-checked.
- Never run nixos-rebuild switch, nixos-rebuild boot, or home-manager switch automatically.
- Never commit, reset, restore, or discard existing user changes without explicit approval.
- Consider both stem and fluff when editing shared modules.
- Ask for permission before executing shell commands or editing files.
- Finish after verification and a concise summary; do not repeat completed investigation.
