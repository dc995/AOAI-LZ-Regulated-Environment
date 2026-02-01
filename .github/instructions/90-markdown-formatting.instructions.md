---
applyTo: '**/*.md'
description: 'Markdown file formatting standards to ensure proper rendering'
---

# Markdown File Formatting Standards

## Critical: No Code Block Wrappers

**NEVER wrap the entire content of a markdown file in triple backticks.**

### ❌ WRONG - File content wrapped in code block

```markdown
```markdown
# Title
Content here...
```
```

### ✅ CORRECT - Plain markdown content

```markdown
# Title
Content here...
```

## File Type Specific Rules

### Agent Files (`*.agent.md`)

Start directly with YAML front matter, no code block wrapper:

```markdown
---
name: 'agent-name'
description: 'Agent description'
---

# Agent Title

Content here...
```

### Instruction Files (`*.instructions.md`)

Start directly with YAML front matter:

```markdown
---
applyTo: '**/*.tf'
description: 'Instruction description'
---

# Instruction Title

Content here...
```

### Prompt Files (`*.prompt.md`)

Start directly with YAML front matter:

```markdown
---
agent: 'agent'
description: 'Prompt description'
---

# Prompt Title

Content here...
```

### Skill Files (`SKILL.md`)

Start directly with YAML front matter:

```markdown
---
name: 'skill-name'
description: 'Skill description'
---

# Skill Title

Content here...
```

### Regular Markdown Files (`README.md`, docs, etc.)

Start directly with heading or content:

```markdown
# Title

Content here...
```

## YAML Front Matter Rules

When files require YAML front matter:

1. Start file with `---` on line 1
2. Add required fields (`description`, `applyTo`, `name`, `agent` as applicable)
3. Close with `---` on its own line
4. Add blank line before content
5. **Never wrap front matter in code blocks**

## Code Blocks Within Content

Code blocks are appropriate **inside** markdown content for:

- Code examples
- Command snippets
- Configuration samples
- Output examples

```markdown
# My Document

Here's an example command:

```bash
terraform plan
```

This is correct usage of code blocks.
```

## Common Mistakes to Avoid

| Mistake | Fix |
|---------|-----|
| ` ```markdown ` at file start | Remove wrapper, start with `#` or `---` |
| ` ```chatagent ` wrapper | Remove wrapper, start with `---` |
| ` ```prompt ` wrapper | Remove wrapper, start with `---` |
| Nested triple backticks | Use single level only |
| Code block around YAML front matter | Remove code block |

## Validation

Before saving any markdown file, verify:

1. [ ] File does NOT start with triple backticks
2. [ ] YAML front matter (if required) starts on line 1 with `---`
3. [ ] No wrapper code blocks around entire content
4. [ ] Code blocks only used for actual code/command examples
5. [ ] File renders correctly in preview
