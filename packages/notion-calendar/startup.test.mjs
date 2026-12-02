import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

const source = readFileSync(process.argv[2], "utf8");
const id = String.raw`[\w$]+`;
const escape = (name) => name.replaceAll("$", "\\$");

function only(pattern, description) {
  const matches = [...source.matchAll(new RegExp(pattern, "g"))];
  assert.equal(matches.length, 1, `Unique upstream code: ${description}`);
  return matches[0];
}

// Returns the source of `function name(...){...}`, skipping braces in strings.
function functionSource(name) {
  const start = only(String.raw`function ${escape(name)}\(`, `function ${name}`).index;
  const stack = [];
  for (let i = source.indexOf("{", start); i < source.length; i++) {
    const character = source[i];
    const top = stack.at(-1);
    if (top === "`" || top === '"' || top === "'") {
      if (character === "\\") i++;
      else if (character === top) stack.pop();
      else if (top === "`" && character === "$" && source[i + 1] === "{") stack.push("{"), i++;
    } else if (character === "`" || character === '"' || character === "'") stack.push(character);
    else if (character === "{") stack.push("{");
    else if (character === "}") {
      stack.pop();
      if (stack.length === 0) return source.slice(start, i + 1);
    }
  }
  throw new Error(`Unterminated function ${name}`);
}

// Upstream identifiers change between releases, so find them by structure.
const [, ready, settings, openedAtLogin, hiddenFlag, hide, showIfAllowed, window, background, resuming] = only(
  String.raw`function (${id})\(\)\{[^{}]{0,200}?\|\|(${id})\(\)\.openAsHidden&&(${id})\(\)\)&&!(${id})\?\(\4=!0,(${id})\(\)\):(${id})\((${id}),\{runningInBackground:(${id}),resumingFromCrashInBackground:(${id})\}\)`,
  "renderer readiness callback",
);
const secondInstance = only(
  String.raw`\.app\.on\(\`second-instance\`,\(e,t\)=>\{t\.includes\(\`--from-login\`\)\|\|\((${id})\(\),${id}\(t\)\)\}\)`,
  "second-instance handler",
);
const activate = secondInstance[1];
const [, show] = only(
  String.raw`function ${escape(activate)}\(\)\{!${escape(window)}&&${id}\.default\.app\.isReady\(\)\?${id}\(\):(${id})\(\)\}`,
  "activation",
);
const extracted = [ready, hide, showIfAllowed, activate, show];

for (const login of [true, false]) {
  let visible = false;
  let shows = 0;
  let onSecondInstance;
  const state = {
    process: { platform: "linux", argv: login ? ["app", "--from-login"] : ["app"] },
    setTimeout: () => {},
    clearTimeout: () => {},
    [settings]: () => ({ openAsHidden: false }),
    [openedAtLogin]: () => login,
    [hiddenFlag]: false,
    [background]: false,
    [resuming]: false,
    [window]: {
      isVisible: () => visible,
      show: () => { visible = true; shows++; },
      hide: () => { visible = false; },
      focus: () => {},
      webContents: { send: () => {} },
    },
    electron: { app: { on: (_event, handler) => { onSecondInstance = handler; } } },
  };
  // Every other upstream global reads as an inert value that tolerates use.
  const inert = new Proxy(function () {}, { get: () => inert, apply: () => inert });
  const scope = new Proxy(state, {
    has: (_, key) => !extracted.includes(key),
    get: (target, key) =>
      key in target ? target[key] : key === Symbol.unscopables ? undefined : inert,
  });
  const run = new Function(
    "scope",
    `with(scope){${extracted.map(functionSource).join("\n")}\nelectron${secondInstance[0]};return ${ready}}`,
  )(scope);

  run();
  run();
  assert.equal(visible, !login, `login=${login}: initial visibility`);
  assert.equal(shows, login ? 0 : 1, `login=${login}: no startup flash`);
  onSecondInstance({}, ["app", "--from-login"]);
  assert.equal(visible, !login, "Duplicate autostart must not raise the window");
  onSecondInstance({}, ["app"]);
  assert.equal(visible, true, "Manual activation shows the window");
  assert.equal(state[background], false, "Manual activation clears background state");
}
console.log("PASS: login stays hidden across readiness callbacks; manual launch and activation show");
