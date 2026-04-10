# MCP Setup Wizard

A comprehensive skill for setting up Model Context Protocol (MCP) servers in Claude Code projects.

## Purpose

Automates the discovery, configuration, and setup of MCP servers for Claude Code projects. This skill solves the common problem of incorrect MCP configuration locations and package names.

## When to Use This Skill

- Setting up a new project with MCP servers
- Adding MCP servers to an existing project
- Troubleshooting MCP connectivity issues
- Migrating MCP configuration between projects
- Discovering available MCP servers

## Prerequisites

- Node.js and npm/npx installed
- Claude Code running in a project directory
- Internet connection for installing MCP packages

## Common MCP Servers

This skill knows about these commonly used MCP servers:

- **@modelcontextprotocol/server-filesystem** - File system access
- **@modelcontextprotocol/server-git** - Git operations
- **@modelcontextprotocol/server-postgresql** - PostgreSQL database access
- **@playwright/mcp** - Browser automation with Playwright
- **@modelcontextprotocol/server-memory** - Persistent memory/notes
- **@modelcontextprotocol/server-brave-search** - Web search
- **@modelcontextprotocol/server-sequential-thinking** - Reasoning tools
- **@upstash/context7-mcp** - Document context management

## Execution Steps

### Step 1: Detect Current Configuration

Use Read tool to check for existing MCP configuration files:
- `.mcp.json` (project-shared config)
- `/Users/nagawa/.claude.json` (user global config)

Output the current configuration status.

If `.mcp.json` exists, output: "Found existing MCP configuration"
If not, output: "No MCP configuration found - will create new"

### Step 2: Ask User for MCP Servers

Use AskUserQuestion tool to ask which MCP servers to set up:

```
Question: "Which MCP servers do you want to set up?"
Options:
1. "Playwright (browser automation)"
2. "PostgreSQL (database access)"
3. "Filesystem (file operations)"
4. "Git (version control)"
5. "Memory (persistent notes)"
6. "All common servers"
7. "Custom package"
```

Allow multiSelect: true

WAIT for user's response.

### Step 3: Gather Configuration Details

For each selected MCP server, collect required configuration:

**Playwright:**
- No additional config needed (uses defaults)

**PostgreSQL:**
- Ask for connection string or show default: `postgresql://user:password@localhost:5432/dbname`
- Use AskUserQuestion or wait for user to provide connection string

**Filesystem:**
- Ask for allowed directories (default: current project directory)

**Git:**
- Ask for repository path (default: current project directory)

**Memory:**
- No additional config needed

**Custom package:**
- Ask user for package name (e.g., "@my-org/my-mcp-server")
- Ask for any required environment variables

### Step 4: Validate MCP Packages

For each selected server, verify the package exists:

Use Bash tool with command:
```bash
npm view [package-name] version
```

If package doesn't exist, output warning and skip to next server.

### Step 5: Create/Update .mcp.json

Build the MCP configuration JSON structure:

```json
{
  "mcpServers": {
    "server-name": {
      "command": "npx",
      "args": ["-y", "package-name"],
      "description": "Description",
      "env": {
        "ENV_VAR": "value"
      }
    }
  }
}
```

**Important rules:**
- Use `.mcp.json` in project root (NOT `.claude/mcp-servers.json`)
- Always include `-y` flag in npx args
- Include description field for clarity
- Only add `env` object if environment variables are needed

Use Write tool to create `/path/to/project/.mcp.json`

### Step 6: Test MCP Server Connectivity

For each configured server, test if it can start:

Use Bash tool with command:
```bash
npx -y [package-name] --help 2>&1 | head -20
```

If help output appears, mark as ✅ working.
If error appears, mark as ❌ failed and show error.

### Step 7: Create Project Documentation

Create or update `.claude/README.md` with MCP server information:

```markdown
# MCP Servers

This project uses the following MCP servers:

- **playwright**: Browser automation for testing
- **postgres**: Database access for [database-name]
- **filesystem**: File operations within project
- **git**: Git version control operations

## Configuration

MCP servers are configured in `.mcp.json` at the project root.

To modify configuration, edit `.mcp.json` and restart Claude Code.
```

### Step 8: Output Success Summary

Output a summary of configured MCP servers:

```
✅ MCP Setup Complete!

Configured servers:
• playwright - Browser automation
• postgres - Database access
• filesystem - File operations
• git - Version control

Configuration file: .mcp.json

Next steps:
1. Restart Claude Code session
2. Verify MCP servers are listed in Claude Code status bar
3. Test MCP tools with a simple command
```

## Common MCP Server Configurations

### Playwright
```json
{
  "playwright": {
    "command": "npx",
    "args": ["-y", "@playwright/mcp"],
    "description": "Browser automation with Playwright"
  }
}
```

### PostgreSQL
```json
{
  "postgres": {
    "command": "npx",
    "args": ["-y", "@modelcontextprotocol/server-postgresql"],
    "env": {
      "POSTGRES_CONNECTION_STRING": "postgresql://user:pass@localhost:5432/db"
    },
    "description": "PostgreSQL database access"
  }
}
```

### Filesystem
```json
{
  "filesystem": {
    "command": "npx",
    "args": [
      "-y",
      "@modelcontextprotocol/server-filesystem",
      "/absolute/path/to/project"
    ],
    "description": "File system operations"
  }
}
```

### Git
```json
{
  "git": {
    "command": "npx",
    "args": [
      "-y",
      "@modelcontextprotocol/server-git",
      "--repository",
      "/absolute/path/to/repo"
    ],
    "description": "Git version control"
  }
}
```

## Common Issues and Solutions

### Issue: MCP servers not appearing in Claude Code

**Cause:** Wrong configuration file location

**Solution:**
- Ensure `.mcp.json` exists in project root
- NOT in `.claude/mcp-servers.json`
- Restart Claude Code session

### Issue: "Package not found" error

**Cause:** Incorrect package name or package doesn't exist

**Solution:**
- Verify package name with `npm view [package] version`
- Common mistake: `@modelcontextprotocol/server-playwright` doesn't exist
- Correct package: `@playwright/mcp`

### Issue: MCP server starts but no tools available

**Cause:** Missing environment variables or incorrect args

**Solution:**
- Check MCP server documentation for required env vars
- Verify args are in correct format (array of strings)
- Test manually: `npx -y [package] --help`

### Issue: Permission errors

**Cause:** File paths not absolute or insufficient permissions

**Solution:**
- Always use absolute paths (e.g., `/Users/nagawa/project`)
- Don't use `~` or relative paths in `.mcp.json`
- Verify directory permissions

### Issue: PostgreSQL connection fails

**Cause:** Invalid connection string or database not running

**Solution:**
- Test connection string with `psql` first
- Format: `postgresql://user:password@host:port/database`
- Ensure database server is running
- Check network access if remote database

## Testing Checklist

After running this skill, verify:

- [ ] `.mcp.json` file created in project root
- [ ] All selected MCP servers listed in configuration
- [ ] Each package name verified to exist
- [ ] Environment variables added where needed
- [ ] Absolute paths used (no relative paths)
- [ ] Documentation created in `.claude/README.md`
- [ ] Claude Code session restarted
- [ ] MCP servers appear in Claude Code status
- [ ] MCP tools are callable (e.g., `mcp__playwright__browser_navigate`)

## Advanced Usage

### Migrating Configuration Between Projects

To copy MCP config from one project to another:

1. Read `.mcp.json` from source project
2. Update paths to match destination project
3. Write to destination `.mcp.json`
4. Test each server

### Setting Up User-Level Global MCP

To configure MCP servers available in ALL projects:

1. Edit `/Users/nagawa/.claude.json`
2. Add `mcpServers` section (same format as `.mcp.json`)
3. Use these for non-project-specific tools (e.g., web search)

### Custom MCP Server Development

To use a locally developed MCP server:

```json
{
  "custom-local": {
    "command": "node",
    "args": ["/absolute/path/to/my-mcp-server/index.js"],
    "description": "My custom MCP server"
  }
}
```

## Package Name Reference

**Correct package names (verified):**
- ✅ `@playwright/mcp` (NOT @modelcontextprotocol/server-playwright)
- ✅ `@modelcontextprotocol/server-filesystem`
- ✅ `@modelcontextprotocol/server-git`
- ✅ `@modelcontextprotocol/server-postgresql`
- ✅ `@modelcontextprotocol/server-memory`
- ✅ `@upstash/context7-mcp`

**Common mistakes:**
- ❌ `@modelcontextprotocol/server-playwright` - doesn't exist
- ❌ `@playwright/mcp@latest` - don't specify version in args
- ❌ `playwright-mcp` - wrong package name

## Related Documentation

- [MCP Protocol Specification](https://modelcontextprotocol.io/)
- [Claude Code MCP Guide](https://docs.claude.com/claude-code/mcp)
- [Available MCP Servers](https://github.com/modelcontextprotocol/servers)

---

**Created:** 2025-10-29
**Version:** 1.0.0
**Author:** Nagawa
