#!/usr/bin/env node

import { spawn } from "node:child_process";
import process from "node:process";

const DEFAULT_COMMAND = "agy";
const DEFAULT_ARGS = ["acp", "--process-per-session"];

function readArgs() {
  const raw = process.env.ANTIGRAVITY_ACP_ARGS;
  if (!raw || raw.trim() === "") {
    return DEFAULT_ARGS;
  }
  let parsed;
  try {
    parsed = JSON.parse(raw);
  } catch (error) {
    throw new Error(`ANTIGRAVITY_ACP_ARGS 必须是 JSON 字符串数组: ${error.message}`);
  }
  if (!Array.isArray(parsed) || parsed.some((value) => typeof value !== "string")) {
    throw new Error("ANTIGRAVITY_ACP_ARGS 必须是 JSON 字符串数组");
  }
  return parsed;
}

function commandName() {
  const value = process.env.ANTIGRAVITY_COMMAND || process.env.AGY_COMMAND;
  return value && value.trim() !== "" ? value : DEFAULT_COMMAND;
}

function reportAndExit(error) {
  process.stderr.write(`antigravity-acp: ${error.message}\n`);
  process.exitCode = 1;
}

let command;
let args;
try {
  command = commandName();
  args = readArgs();
} catch (error) {
  reportAndExit(error);
}

if (process.exitCode !== undefined) {
  process.exit();
}

const child = spawn(command, args, {
  cwd: process.cwd(),
  env: { ...process.env },
  stdio: ["pipe", "pipe", "pipe"],
  shell: process.platform === "win32" && /\.(cmd|bat)$/i.test(command),
  windowsHide: true,
});

process.stdin.pipe(child.stdin);
child.stdout.pipe(process.stdout);
child.stderr.pipe(process.stderr);

const ignorePipeError = () => {};
process.stdin.on("error", ignorePipeError);
child.stdin.on("error", ignorePipeError);
child.stdout.on("error", ignorePipeError);
child.stderr.on("error", ignorePipeError);

let stopping = false;
let finished = false;
function stop(signal) {
  if (stopping) {
    return;
  }
  stopping = true;
  child.kill(signal);
  setTimeout(() => {
    if (!child.killed) {
      child.kill();
    }
  }, 3000).unref();
}

process.once("SIGINT", () => stop("SIGINT"));
process.once("SIGTERM", () => stop("SIGTERM"));

function finish(code) {
  if (finished) {
    return;
  }
  finished = true;
  process.stdin.unpipe(child.stdin);
  child.stdin.destroy();
  process.stdin.pause();
  process.exitCode = code;
  setImmediate(() => process.exit(code));
}

child.once("error", (error) => {
  process.stderr.write(`antigravity-acp: 无法启动 ${command}: ${error.message}\n`, () => finish(127));
});

child.once("exit", (code, signal) => {
  finish(signal ? 1 : code ?? 1);
});
