#!/usr/bin/env node

/**
 * Multi-Agent Orchestrator
 * Coordinates between Project Manager and specialist agents
 */

const { readFileSync, writeFileSync } = require('fs');
const { join } = require('path');

const AGENTS_DIR = '/root/.openclaw/workspace/agents';
const ROLES = {
  PROJECT_MANAGER: 'PROJECT_MANAGER',
  RESEARCH: 'RESEARCH_AGENT',
  CODER: 'CODER_AGENT',
  TESTER: 'TESTER_AGENT',
  DOCUMENTATION: 'DOCUMENTATION_AGENT'
};

function getRoleDefinition(role) {
  const path = join(AGENTS_DIR, `${role}.md`);
  try {
    return readFileSync(path, 'utf-8');
  } catch (error) {
    throw new Error(`Role definition not found: ${role}`);
  }
}

function getProtocol() {
  const path = join(AGENTS_DIR, 'COORDINATION_PROTOCOL.md');
  try {
    return readFileSync(path, 'utf-8');
  } catch (error) {
    throw new Error('Protocol not found');
  }
}

/**
 * Generate a prompt for a specialist agent
 */
function generateSpecialistPrompt(role, task, context) {
  const roleDefinition = getRoleDefinition(role);

  return `
${roleDefinition}

## Current Task

${task}

${context ? `## Context\n\n${context}` : ''}

Execute this task according to your role definition above. Report your findings back to the Project Manager.
`.trim();
}

/**
 * Generate a task breakdown for the Project Manager
 */
function generateTaskPlan(userRequest) {
  return `
## Task: ${userRequest}

### Analysis Required

Break down this task into subtasks and delegate to appropriate specialist agents:

1. **Research needed?** → What information do we need to gather?
2. **Code needed?** → What needs to be implemented?
3. **Testing needed?** → What should be validated?
4. **Documentation needed?** → What needs to be documented?

### Available Agents

- **Research Agent**: Find best practices, patterns, examples
- **Coder Agent**: Write and implement code
- **Tester Agent**: Review and validate code
- **Documentation Agent**: Create user-facing documentation

### Protocol

Follow the coordination protocol defined in COORDINATION_PROTOCOL.md.
`.trim();
}

module.exports = {
  ROLES,
  getRoleDefinition,
  getProtocol,
  generateSpecialistPrompt,
  generateTaskPlan
};
