# Multi-Agent System

A coordinated team of 5 AI agents for development tasks.

## Architecture

```
User (Discord) → Project Manager → [Research, Coder, Tester, Documentation]
                                    ↓
                            Coordination Protocol
```

## Roles

| Agent | Responsibility |
|-------|---------------|
| **Project Manager** | Orchestrates tasks, communicates with user, makes decisions |
| **Research Agent** | Finds best practices, patterns, and examples |
| **Coder Agent** | Implements code following best practices |
| **Tester Agent** | Reviews code, finds bugs, suggests improvements |
| **Documentation Agent** | Creates user-facing documentation |

## How It Works

1. User sends task to Project Manager via Discord
2. PM breaks down task and delegates to specialists
3. Specialists execute and report back
4. PM synthesizes results and reports to user

## Files

- `PROJECT_MANAGER.md` - PM role definition
- `RESEARCH_AGENT.md` - Research agent role
- `CODER_AGENT.md` - Coder agent role
- `TESTER_AGENT.md` - Tester agent role
- `DOCUMENTATION_AGENT.md` - Documentation agent role
- `COORDINATION_PROTOCOL.md` - How agents communicate
- `orchestrator.js` - Helper functions for coordination

## Usage

From the main session (Project Manager mode):

```javascript
// Spawn a specialist agent
sessions_spawn({
  task: generateSpecialistPrompt(ROLES.RESEARCH, "Find best retry patterns"),
  label: "research-task-name"
})

// Send message to a running agent
sessions_send({
  sessionKey: "agent:main:spawn:research-task-name",
  message: "Focus on Node.js implementations"
})
```

## Guardrails

- ❌ Never deploy to production without user approval
- ❌ Never push to main branch directly
- ❌ Never delete files without confirmation
- ✅ Always create feature branches
- ✅ Always ask for clarification when unclear
- ✅ Report status regularly to user

## Test

Run a test task to verify the system works:

```javascript
// Send this message to test the system:
"Test: Create a simple hello-world function and document it"
```

The PM should:
1. Break down the task
2. Spawn Coder agent (no research needed for simple task)
3. Spawn Tester agent to review
4. Spawn Documentation agent
5. Report back with results
