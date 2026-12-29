# Install tools outside Nix

These tools manage their own versions, so install them by hand on each new machine after the first rebuild. Nix also installs Claude Code and OpenCode, but the copies below come first on `PATH`.

## .NET SDKs

Nix installs `dotnetup`, which installs the SDKs:

```
dotnetup install 8 9 10 latest
```

## Rust

Nix installs `rustup`, which installs the toolchain:

```
rustup default stable
```

## Blood

```
curl -fsSL https://raw.githubusercontent.com/anomalyco/blood/HEAD/tools/install/install.sh | sh
```

The Blood agent skill links into `~/.blood`, so it's broken until you run this.

## Aspire

```
curl -sSL https://aspire.dev/install.sh | bash
aspire certs trust
```

## Claude Code

Log in twice, once for each account. The second account has its own config directory.

```
curl -fsSL https://claude.ai/install.sh | bash
claude auth login
CLAUDE_CONFIG_DIR=~/.config/claude-personal claude auth login
```

## OpenCode

Set up Claude Code first, because the `claude-agent` provider uses both of its logins.

```
bun install -g --trust @opencode/cli
opencode auth login github-copilot
opencode auth login claude-agent
opencode auth login opencode-go
```

## Antigravity CLI

Install `agy`, then run it once to sign in:

```
curl -fsSL https://antigravity.google/cli/install.sh | bash
agy
```
