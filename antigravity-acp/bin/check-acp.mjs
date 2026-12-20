#!/usr/bin/env node

import { spawn } from "node:child_process";
import { createInterface } from "node:readline";
import process from "node:process";
import { fileURLToPath } from "node:url";
import { dirname, resolve } from "node:path";

const here = dirname(fileURLToPath(import.meta.url));
const entry = resolve(here, "antigravity-acp.mjs");
const timeoutMs = Number.parseInt(process.env.ANTIGRAVITY_ACP_CHECK_TIMEOUT_MS || "30000", 10);

function fail(message) {
  throw new Error(`ACP 校验失败: ${message}`);
}

function withTimeout(promise, label) {
  return Promise.race([
    promise,
    new Promise((_, reject) => {
      setTimeout(() => reject(new Error(`${label} 超时（${timeoutMs} ms）`)), timeoutMs).unref();
    }),
  ]);
}

const child = spawn(process.execPath, [entry], {
  cwd: process.cwd(),
  env: { ...process.env },
  stdio: ["pipe", "pipe", "pipe"],
  windowsHide: true,
});
const lines = createInterface({ input: child.stdout });
let nextId = 1;
const pending = new Map();
let stderr = "";

child.stderr.setEncoding("utf8");
child.stderr.on("data", (chunk) => {
  stderr += chunk;
});

child.once("error", (error) => {
  for (const waiter of pending.values()) {
    waiter.reject(error);
  }
  pending.clear();
});

child.stdin.on("error", (error) => {
  for (const waiter of pending.values()) {
    waiter.reject(error);
  }
  pending.clear();
});

child.once("exit", (code, signal) => {
  const detail = signal ? `signal ${signal}` : `exit ${code}`;
  for (const waiter of pending.values()) {
    waiter.reject(new Error(`适配器已结束（${detail}）${stderr ? `：${stderr.trim()}` : ""}`));
  }
  pending.clear();
});

lines.on("line", (line) => {
  if (line.trim() === "") {
    return;
  }
  let message;
  try {
    message = JSON.parse(line);
  } catch {
    for (const reject of pending.values()) {
      reject(new Error(`stdout 包含非 JSON-RPC 行: ${line}`));
    }
    pending.clear();
    return;
  }
  if (message.method && message.id !== undefined && message.id !== null) {
    child.stdin.write(`${JSON.stringify({
      jsonrpc: "2.0",
      id: message.id,
      error: { code: -32601, message: "校验工具不提供服务器请求方法" },
    })}\n`);
    return;
  }
  const waiter = pending.get(message.id);
  if (!waiter) {
    return;
  }
  pending.delete(message.id);
  if (message.error) {
    waiter.reject(new Error(`JSON-RPC ${message.error.code}: ${message.error.message}`));
  } else {
    waiter.resolve(message.result);
  }
});

function request(method, params) {
  const id = nextId++;
  return withTimeout(new Promise((resolve, reject) => {
    pending.set(id, { resolve, reject });
    child.stdin.write(`${JSON.stringify({ jsonrpc: "2.0", id, method, params })}\n`);
  }), method);
}

try {
  const initialized = await request("initialize", {
    protocolVersion: 1,
    clientInfo: { name: "zeron-antigravity-acp-check", version: "0.1.0" },
    clientCapabilities: {
      fs: { readTextFile: false, writeTextFile: false },
      terminal: false,
      elicitation: { form: {}, url: {} },
    },
  });
  if (!initialized || initialized.protocolVersion !== 1) {
    fail("initialize 没有协商 ACP v1");
  }
  if (!initialized.agentInfo || typeof initialized.agentInfo.name !== "string") {
    fail("initialize 缺少 agentInfo.name");
  }
  if (typeof initialized.agentInfo.version !== "string") {
    fail("initialize 缺少 agentInfo.version");
  }
  if (!initialized.agentCapabilities || typeof initialized.agentCapabilities !== "object") {
    fail("initialize 缺少 agentCapabilities");
  }
  console.log(JSON.stringify({
    ok: true,
    protocolVersion: initialized.protocolVersion,
    agent: initialized.agentInfo,
    capabilities: initialized.agentCapabilities,
  }, null, 2));
} catch (error) {
  process.stderr.write(`${error.message}\n`);
  process.exitCode = 1;
} finally {
  child.kill();
}
