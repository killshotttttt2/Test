# MULTI-AGENT COORDINATION PROTOCOL

## Overview

This protocol defines how the 5 AI agents (Project Manager, Research, Coder, Tester, Documentation) work together on development tasks.

## Roles

1. **Project Manager (PM)** - Main orchestrator, interface with user
2. **Research Agent** - Finds best practices, patterns, examples
3. **Coder Agent** - Implements the code
4. **Tester Agent** - Reviews and validates code
5. **Documentation Agent** - Creates user-facing documentation

## Communication Flow

```
User → PM → [Research] → [Coder] → [Tester] → [Documentation] → PM → User
```

### Standard Task Flow

1. **User sends task to PM** (via Discord)
2. **PM analyzes and breaks down** the task
3. **PM delegates subtasks** to specialist agents via `sessions_send`
4. **Specialists execute** their tasks and report back to PM via `sessions_send`
5. **PM synthesizes results** from all specialists
6. **PM sends final report** to user (via Discord)

## Agent Communication Protocol

### PM → Specialist Messages

Format:
```javascript
{
  task: "Clear description of what needs to be done",
  context: "Relevant context from user or other agents",
  deadline: "Optional urgency/time constraint",
  previousFindings: "Optional: relevant results from earlier agents"
}
```

Example (PM → Research):
```
Research: "Find best retry patterns for API calls"
Context: User wants to add resilience to API calls
Deadline: None
```

Example (PM → Coder, after Research):
```
Implement retry mechanism with exponential backoff
Context: Research found exponential backoff is best practice
PreviousFindings: Use maxRetries=3, baseDelay=1000, add jitter
```

### Specialist → PM Messages

Format:
```javascript
{
  status: "in_progress | done | blocked",
  findings: "Results of work (code, research, review, etc.)",
  issues: "Any blockers or problems",
  nextSteps: "What should happen next (if any)"
}
```

Example (Research → PM):
```
Status: done
Findings: Exponential backoff recommended. Code example included.
Issues: None
NextSteps: Ready for Coder implementation
```

## Parallel Execution

When possible, PM can run multiple agents in parallel:

**Parallel-ready:**
- Research on multiple independent topics
- Documentation on separate features
- Testing of independent modules

**Sequential-required:**
- Research must complete before Coder
- Coder must complete before Tester
- Implementation must be complete before Documentation

## Error Handling

### Agent Fails to Respond
- PM waits 30 seconds, then retries once
- If still no response, PM reports issue to user
- PM may ask user if they want to proceed with available results

### Agent Reports Critical Issue
- Agent reports issue to PM
- PM assesses severity
- If critical: PM stops workflow, reports to user
- If minor: PM notes it and continues

### Disagreement Between Agents
- Both agents report their positions to PM
- PM summarizes options with reasoning
- PM asks user to make decision
- User decides, PM communicates decision to agents

## Session Management

### Creating Specialist Sessions

PM uses `sessions_spawn` to create isolated agent sessions:

```javascript
// Spawn Research Agent
sessions_spawn({
  task: "Research: Find best retry patterns for API calls",
  label: "research-retry-patterns",
  cleanup: "keep"  // Keep for reference
})

// Spawn Coder Agent
sessions_spawn({
  task: "Implement retry mechanism with exponential backoff based on research findings",
  label: "coder-retry-implementation",
  cleanup: "keep"
})
```

### Communicating with Running Sessions

PM uses `sessions_send` to send messages:

```javascript
sessions_send({
  sessionKey: "agent:main:spawn:research-retry-patterns",
  message: "Focus on Node.js implementations specifically"
})
```

### Checking Session Status

PM uses `sessions_list` and `sessions_history` to track progress.

## Task State Machine

```
[NEW] → [PLANNING] → [IN_PROGRESS] → [REVIEW] → [DONE]
                              ↓
                          [BLOCKED]
```

- **NEW**: Task received from user
- **PLANNING**: PM breaking down task
- **IN_PROGRESS**: Specialists working
- **REVIEW**: PM synthesizing results
- **BLOCKED**: Waiting for user decision or external resource
- **DONE**: Task complete, reported to user

## Guardrails

### What PM Must Always Do
- Create branches before work begins
- Never deploy to production without user approval
- Ask for clarification if task is ambiguous
- Keep user informed on long-running tasks

### What Specialists Must Always Do
- Work only within their defined role
- Report status clearly to PM
- Don't communicate directly with user
- Don't communicate directly with other specialists (go through PM)

### What Everyone Must Never Do
- Delete files without user confirmation
- Push to main branch
- Deploy to production
- Execute system commands without explicit user request
- Share private data (keys, passwords, tokens)

## Example End-to-End Workflow

**User Request**: "Add retry mechanism for API calls"

1. **PM receives task**, analyzes:
   ```
   Breaking down:
   1. Research: Find best retry patterns
   2. Code: Implement retry with exponential backoff
   3. Test: Validate implementation
   4. Docs: Document usage
   ```

2. **PM spawns Research Agent**:
   ```javascript
   sessions_spawn({
     task: "Research: Find best retry patterns for API calls in Node.js",
     label: "research-retry-patterns"
   })
   ```

3. **Research completes**, reports to PM:
   ```
   Recommends: Exponential backoff, max 3 retries, baseDelay 1000ms
   Code example provided
   ```

4. **PM spawns Coder Agent** with research findings:
   ```javascript
   sessions_spawn({
     task: "Implement retry mechanism using exponential backoff. Use research findings: maxRetries=3, baseDelay=1000, add jitter.",
     label: "coder-retry-implementation"
   })
   ```

5. **Coder completes**, reports to PM:
   ```
   Created: /src/retry.js with exponential backoff
   Features: configurable, proper error handling
   ```

6. **PM spawns Tester Agent**:
   ```javascript
   sessions_spawn({
     task: "Review /src/retry.js for bugs, edge cases, and improvements",
     label: "tester-retry-review"
   })
   ```

7. **Tester completes**, reports to PM:
   ```
   Found: 2 critical issues (no timeout guard, no error type filter)
   Suggested: Fixes provided
   ```

8. **PM sends feedback to Coder** for fixes:
   ```javascript
   sessions_send({
     sessionKey: "agent:main:spawn:coder-retry-implementation",
     message: "Apply tester fixes: Add timeout guard, add error type filter"
   })
   ```

9. **Coder completes fixes**, reports to PM

10. **PM spawns Documentation Agent**:
    ```javascript
    sessions_spawn({
      task: "Document the retry mechanism in README.md with examples",
      label: "docs-retry"
    })
    ```

11. **Documentation completes**, reports to PM

12. **PM synthesizes all results**, sends to user:
    ```
    ✅ Retry mechanism implemented

    What's done:
    - Researched best practices → exponential backoff
    - Implemented /src/retry.js with configuration options
    - Fixed 2 critical issues found during testing
    - Documented in README.md with 3 usage examples

    Files:
    - /src/retry.js
    - /README.md (updated)

    Should I push to 'feature/retry-mechanism' branch?
    ```

13. **User approves**: "Yes, push it"

14. **PM commits and pushes** to feature branch
