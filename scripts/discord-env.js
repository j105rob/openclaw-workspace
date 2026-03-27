'use strict';
const fs = require('fs');
const path = require('path');

const SCRIPT_DIR = __dirname;

function resolveWorkspaceRoots() {
  const roots = [];
  if (process.env.OPENCLAW_WORKSPACE) {
    roots.push(path.resolve(process.env.OPENCLAW_WORKSPACE));
  }
  roots.push(path.resolve(SCRIPT_DIR, '..'));
  if (process.env.HOME) {
    roots.push(path.join(process.env.HOME, '.openclaw/workspace'));
  }
  const seen = new Set();
  const unique = [];
  for (const r of roots) {
    if (seen.has(r)) continue;
    seen.add(r);
    unique.push(r);
  }
  return unique;
}

function parseEnvFile(filePath) {
  let raw;
  try {
    raw = fs.readFileSync(filePath, 'utf8');
  } catch {
    return;
  }
  for (const line of raw.split(/\n/)) {
    const trimmed = line.trim();
    if (!trimmed || trimmed.startsWith('#')) continue;
    const eq = trimmed.indexOf('=');
    if (eq === -1) continue;
    const key = trimmed.slice(0, eq).trim();
    let val = trimmed.slice(eq + 1).trim();
    if (
      (val.startsWith('"') && val.endsWith('"')) ||
      (val.startsWith("'") && val.endsWith("'"))
    ) {
      val = val.slice(1, -1);
    }
    if (process.env[key] === undefined) {
      process.env[key] = val;
    }
  }
}

function loadWorkspaceEnvFiles() {
  for (const root of resolveWorkspaceRoots()) {
    parseEnvFile(path.join(root, '.env'));
  }
}

function resolveWorkspaceRoot() {
  for (const root of resolveWorkspaceRoots()) {
    if (fs.existsSync(path.join(root, '.env'))) {
      return root;
    }
  }
  return path.resolve(SCRIPT_DIR, '..');
}

function getDiscordBotToken() {
  loadWorkspaceEnvFiles();
  const t = process.env.DISCORD_BOT_TOKEN;
  if (!t || !String(t).trim()) {
    console.error(
      'Missing DISCORD_BOT_TOKEN. Set it in the environment or in .env (OPENCLAW_WORKSPACE, repo root, or ~/.openclaw/workspace/.env).'
    );
    process.exit(1);
  }
  return String(t).trim();
}

const WORKSPACE_ROOT = resolveWorkspaceRoot();

module.exports = { getDiscordBotToken, WORKSPACE_ROOT, loadWorkspaceEnvFiles };
