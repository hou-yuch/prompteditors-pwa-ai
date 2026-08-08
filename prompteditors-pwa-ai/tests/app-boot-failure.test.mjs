import assert from "node:assert/strict";
import fs from "node:fs/promises";
import path from "node:path";
import vm from "node:vm";
import { fileURLToPath } from "node:url";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");

class StubEl {
  constructor(id, listeners) {
    this.id = id;
    this.value = "";
    this.textContent = "";
    this.innerHTML = "";
    this.hidden = false;
    this.className = "";
    this.children = [];
    this.classList = { add() {}, remove() {} };
    this.listeners = listeners;
  }
  addEventListener(type, handler) {
    this.listeners.push({ id: this.id, type, handler });
  }
  appendChild(child) {
    this.children.push(child);
    return child;
  }
  append(...children) {
    this.children.push(...children);
  }
  add(option) {
    this.children.push(option);
    if (!this.value) this.value = option.value;
  }
  showModal() {}
  close() {}
}

async function runWithFailingFetch() {
  const html = await fs.readFile(path.join(root, "index.html"), "utf8");
  const appCode = await fs.readFile(path.join(root, "app.js"), "utf8");
  const coreCode = await fs.readFile(path.join(root, "semi-auto-core.js"), "utf8");
  const ids = [...html.matchAll(/id=\"([^\"]+)\"/g)].map(match => match[1]);
  const listeners = [];
  const elements = Object.fromEntries(ids.map(id => [id, new StubEl(id, listeners)]));
  const sandbox = {
    window: { addEventListener() {} },
    document: {
      getElementById: id => elements[id] || null,
      createElement: tag => new StubEl(tag, listeners)
    },
    Option: function Option(text, value) { return { text, value: value ?? text }; },
    localStorage: { getItem() { return null; }, setItem() {} },
    navigator: { serviceWorker: { register() {} }, clipboard: { writeText: async () => {} } },
    console: { error() {} },
    fetch: async () => { throw new Error("data load failed"); },
    setTimeout: () => 1,
    clearTimeout: () => {},
    confirm: () => true,
    crypto: { randomUUID: () => "uuid" },
    Blob: function Blob() {},
    URL: { createObjectURL() { return ""; }, revokeObjectURL() {} }
  };
  sandbox.window.window = sandbox.window;
  vm.createContext(sandbox);
  vm.runInContext(coreCode, sandbox, { filename: "semi-auto-core.js" });
  vm.runInContext(appCode, sandbox, { filename: "app.js" });
  await new Promise(resolve => setTimeout(resolve, 20));
  return listeners;
}

const listeners = await runWithFailingFetch();
assert.ok(listeners.some(listener => listener.id === "copyBtn" && listener.type === "click"));
assert.ok(listeners.some(listener => listener.id === "semiAutoBtn" && listener.type === "click"));
