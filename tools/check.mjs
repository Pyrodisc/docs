import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const textFiles = /\.(md|lua|json|ya?ml|mjs|js|txt)$|^\.git(ignore|attributes)$/;
const allowedFiles = /\.(md|lua|png|ya?ml|mjs)$|^(LICENSE|LICENSE-CODE|\.gitignore|\.gitattributes)$/;
const skipped = new Set([".git", "node_modules"]);
const unchecked = new Set(["LICENSE", "LICENSE-CODE", "tools/check.mjs", "tools/private-words.txt"]);
const publicHosts = new Set(["www.pyrodisc.one", "docs.pyrodisc.one", "help.pyrodisc.one", "api.pyrodisc.one"]);

const rules = [
  ["em dash", new RegExp(String.fromCharCode(0x2014))],
  ["email address", /[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\.[A-Za-z]{2,}/],
  ["path from a computer", /\b[A-Za-z]:\\|\/(home|Users|root|var|etc|opt)\/|%[A-Z]+%/],
  ["IP address or local host", /\b\d{1,3}(\.\d{1,3}){3}\b|\blocalhost\b/i],
  ["memory address", /\b0x[0-9A-Fa-f]{5,}\b/],
  ["API key", /pd_live_[A-Za-z0-9_-]{30,}/],
  ["secret", /-----BEGIN [A-Z ]*PRIVATE KEY|gh[pousr]_[A-Za-z0-9]{20,}|AKIA[A-Z0-9]{16}|xox[abp]-[A-Za-z0-9-]{10,}|eyJ[A-Za-z0-9_-]{20,}\.eyJ/],
  ["repository name", /\bpyrodisc-[a-z0-9]/i],
];

const privateWords = path.join(root, "tools", "private-words.txt");
if (fs.existsSync(privateWords)) {
  for (const line of fs.readFileSync(privateWords, "utf8").split(/\r?\n/)) {
    if (line.trim() && !line.startsWith("#")) rules.push([`private word (${line.trim()})`, new RegExp(line.trim(), "i")]);
  }
}

function walk(dir) {
  return fs.readdirSync(dir, { withFileTypes: true }).flatMap((entry) => {
    if (skipped.has(entry.name)) return [];
    const full = path.join(dir, entry.name);
    return entry.isDirectory() ? walk(full) : [full];
  });
}

function anchorOf(heading) {
  return heading.trim().toLowerCase().replace(/[^\w\- ]/g, "").replace(/ /g, "-");
}

function anchorsIn(file) {
  const text = fs.readFileSync(file, "utf8").replace(/```[\s\S]*?```/g, "");
  return new Set([...text.matchAll(/^#{1,6} (.+)$/gm)].map((match) => anchorOf(match[1])));
}

const problems = [];
const files = walk(root);

for (const file of files) {
  const relative = path.relative(root, file).replaceAll("\\", "/");
  const name = path.basename(file);
  if (relative === "tools/private-words.txt") continue;
  if (!allowedFiles.test(name)) problems.push(`${relative}: this kind of file is not expected here`);
  if (unchecked.has(relative) || !textFiles.test(name)) continue;

  const lines = fs.readFileSync(file, "utf8").split(/\r?\n/);
  lines.forEach((line, index) => {
    const where = `${relative}:${index + 1}`;
    for (const [label, pattern] of rules) {
      if (pattern.test(line)) problems.push(`${where}: ${label}`);
    }
    for (const match of line.matchAll(/\b([a-z0-9]+\.pyrodisc\.one)\b/gi)) {
      if (!publicHosts.has(match[1].toLowerCase())) problems.push(`${where}: host ${match[1]} is not a public site`);
    }
    for (const match of line.matchAll(/github\.com\/([\w.-]+\/[\w.-]+)/gi)) {
      if (match[1].toLowerCase() !== "pyrodisc/docs") problems.push(`${where}: link to another repository (${match[1]})`);
    }
    if (!name.endsWith(".md")) return;
    const prose = line.replace(/`[^`]*`/g, "");
    const targets = [...prose.matchAll(/\]\(([^)\s]+)\)/g), ...prose.matchAll(/(?:href|src)="([^"]+)"/g)].map((match) => match[1]);
    for (const target of targets) {
      if (/^(https?:|mailto:)/.test(target)) continue;
      const [linkPath, anchor] = target.split("#");
      const resolved = linkPath ? path.resolve(path.dirname(file), linkPath) : file;
      if (!resolved.startsWith(root) || !fs.existsSync(resolved)) {
        problems.push(`${where}: broken link ${target}`);
      } else if (anchor && resolved.endsWith(".md") && !anchorsIn(resolved).has(anchor)) {
        problems.push(`${where}: no heading for ${target}`);
      }
    }
  });
}

if (problems.length) {
  console.error(problems.join("\n"));
  console.error(`\n${problems.length} problem(s) in ${files.length} files.`);
  process.exit(1);
}
console.log(`checked ${files.length} files, no problems.`);
