const { createHash } = require("node:crypto");
const { readFileSync, writeFileSync } = require("node:fs");

const formulaPath = "Formula/concord-proxy.rb";
const repo = "concord-net/concord";
const githubOrigin = "https://github.com";
const releaseApiUrl = `https://api.github.com/repos/${repo}/releases/latest`;
const versionPattern = /^\d+(?:\.\d+)+(?:\+\d+)?$/;
const sha256Pattern = /^[a-f0-9]{64}$/;
const targets = [
  ["macosArm", "aarch64-apple-darwin"],
  ["macosIntel", "x86_64-apple-darwin"],
  ["linuxArm", "aarch64-unknown-linux-gnu"],
  ["linuxIntel", "x86_64-unknown-linux-gnu"],
];

function githubHeaders(accept) {
  const headers = {
    "Accept": accept,
    "User-Agent": "xixu-me-homebrew-tap",
  };
  if (process.env.GH_TOKEN) {
    headers.Authorization = `Bearer ${process.env.GH_TOKEN}`;
  }
  return headers;
}

function compareVersions(a, b) {
  const [aBase, aBuild = "0"] = a.split("+");
  const [bBase, bBuild = "0"] = b.split("+");
  const aParts = aBase.split(".").map(Number);
  const bParts = bBase.split(".").map(Number);
  const length = Math.max(aParts.length, bParts.length);
  for (let i = 0; i < length; i += 1) {
    const diff = (aParts[i] ?? 0) - (bParts[i] ?? 0);
    if (diff !== 0) return diff;
  }
  return Number(aBuild) - Number(bBuild);
}

function validateAsset(asset, tag, triple) {
  if (!asset || typeof asset !== "object") {
    throw new Error(`Missing release asset metadata for ${triple}`);
  }
  const { name, downloadUrl, sha256 } = asset;
  const expectedPrefix = `/${repo}/releases/download/${encodeURIComponent(tag)}/`;
  const assetNamePattern = new RegExp(`^concord-v[0-9.+]+-${triple}\\.tar\\.gz$`);
  const url = new URL(downloadUrl);
  if (
    typeof name !== "string" || !assetNamePattern.test(name) ||
    !sha256Pattern.test(sha256) || url.origin !== githubOrigin ||
    url.href !== githubOrigin + expectedPrefix + name
  ) {
    throw new Error(`Invalid Concord release asset metadata for ${triple}`);
  }
  return { name, downloadUrl, sha256 };
}

function validateRelease(release) {
  if (!release || typeof release !== "object") {
    throw new Error("Invalid Concord release payload");
  }
  const { version, tag, assets } = release;
  if (
    typeof version !== "string" || !versionPattern.test(version) ||
    tag !== `v${version}` || !assets || typeof assets !== "object"
  ) {
    throw new Error("Invalid Concord release version or tag");
  }
  const validatedAssets = {};
  for (const [key, triple] of targets) {
    validatedAssets[key] = validateAsset(assets[key], tag, triple);
  }
  return { version, tag, assets: validatedAssets };
}

function parseSha256Sums(text) {
  const checksums = new Map();
  for (const line of text.split(/\r?\n/)) {
    const trimmed = line.trim();
    if (!trimmed) continue;
    const match = trimmed.match(/^([a-f0-9]{64})\s+([^\s]+)$/);
    if (!match) {
      throw new Error(`Unexpected SHA256SUMS line: ${trimmed}`);
    }
    checksums.set(match[2], match[1]);
  }
  return checksums;
}

async function discover() {
  const response = await fetch(releaseApiUrl, {
    headers: githubHeaders("application/vnd.github+json"),
    signal: AbortSignal.timeout(15_000),
  });
  if (!response.ok) {
    throw new Error(`Could not fetch latest Concord release (HTTP ${response.status})`);
  }
  const latest = await response.json();
  if (latest.draft || latest.prerelease) {
    throw new Error("Latest Concord release is a draft or prerelease");
  }
  const tag = latest.tag_name;
  if (typeof tag !== "string" || !tag.startsWith("v")) {
    throw new Error(`Unexpected Concord release tag: ${tag}`);
  }
  const version = tag.slice(1);
  if (!versionPattern.test(version)) {
    throw new Error(`Unexpected Concord release version: ${version}`);
  }

  const releaseAssets = Array.isArray(latest.assets) ? latest.assets : [];
  const expectedPrefix = `${githubOrigin}/${repo}/releases/download/${encodeURIComponent(tag)}/`;
  const sumsAsset = releaseAssets.find((item) => item.name === "SHA256SUMS");
  if (!sumsAsset || sumsAsset.browser_download_url !== `${expectedPrefix}SHA256SUMS`) {
    throw new Error(`Missing SHA256SUMS asset in Concord ${tag}`);
  }

  const sumsResponse = await fetch(sumsAsset.browser_download_url, {
    headers: { "User-Agent": "xixu-me-homebrew-tap" },
    signal: AbortSignal.timeout(15_000),
  });
  if (!sumsResponse.ok) {
    throw new Error(`Could not download SHA256SUMS for Concord ${tag} (HTTP ${sumsResponse.status})`);
  }
  const checksums = parseSha256Sums(await sumsResponse.text());

  const assets = {};
  for (const [key, triple] of targets) {
    const assetPattern = new RegExp(`^concord-v[0-9.+]+-${triple}\\.tar\\.gz$`);
    const match = releaseAssets.find((item) => typeof item.name === "string" && assetPattern.test(item.name));
    if (!match) {
      throw new Error(`Missing Concord ${tag} archive for ${triple}`);
    }
    const sha256 = checksums.get(match.name);
    if (!sha256) {
      throw new Error(`Missing SHA256SUMS entry for ${match.name}`);
    }
    assets[key] = validateAsset(
      { name: match.name, downloadUrl: match.browser_download_url, sha256 },
      tag,
      triple,
    );
  }

  return validateRelease({ version, tag, assets });
}

async function verifyAsset(triple, { downloadUrl, sha256 }) {
  const response = await fetch(downloadUrl, {
    headers: { "User-Agent": "xixu-me-homebrew-tap" },
    signal: AbortSignal.timeout(480_000),
  });
  if (!response.ok) {
    throw new Error(`Could not download Concord archive for ${triple} (HTTP ${response.status})`);
  }

  const hash = createHash("sha256");
  for await (const chunk of response.body) hash.update(chunk);
  if (hash.digest("hex") !== sha256) {
    throw new Error(`SHA-256 mismatch for Concord ${triple}`);
  }
  console.error(`Verified Concord ${triple} SHA-256`);
}

async function main() {
  const mode = process.argv[2];
  if (!["discover", "verify", "bump"].includes(mode)) {
    throw new Error("Expected discover, verify or bump");
  }

  if (mode === "verify") {
    const release = validateRelease(JSON.parse(process.env.CONCORD_RELEASE));
    await Promise.all(targets.map(([key, triple]) => verifyAsset(triple, release.assets[key])));
    return;
  }

  const formula = readFileSync(formulaPath, "utf8");
  const entries = new RegExp(
    [
      '^  version "([^"]+)"',
      "([\\s\\S]*?)",
      "  on_macos do",
      "    on_arm do",
      '      url "[^"\\n]+"',
      '      sha256 "[a-f0-9]{64}"',
      "    end",
      "    on_intel do",
      '      url "[^"\\n]+"',
      '      sha256 "[a-f0-9]{64}"',
      "    end",
      "  end",
      "",
      "  on_linux do",
      "    on_arm do",
      '      url "[^"\\n]+"',
      '      sha256 "[a-f0-9]{64}"',
      "    end",
      "    on_intel do",
      '      url "[^"\\n]+"',
      '      sha256 "[a-f0-9]{64}"',
      "    end",
      "  end$",
    ].join("\n"),
    "m",
  );
  const matched = formula.match(entries);
  const current = matched?.[1];
  const middle = matched?.[2];
  if (!current || !versionPattern.test(current) || middle === undefined) {
    throw new Error("Unexpected Concord Proxy formula format");
  }

  const release = mode === "discover" ? await discover() : validateRelease(JSON.parse(process.env.CONCORD_RELEASE));
  if (compareVersions(release.version, current) <= 0) {
    console.error(`Concord Proxy ${current} is up to date`);
    return;
  }

  if (mode === "discover") {
    console.log(JSON.stringify(release));
    return;
  }

  const { macosArm, macosIntel, linuxArm, linuxIntel } = release.assets;
  const replacement = [
    `  version "${release.version}"`,
    middle,
    "  on_macos do",
    "    on_arm do",
    `      url "${macosArm.downloadUrl}"`,
    `      sha256 "${macosArm.sha256}"`,
    "    end",
    "    on_intel do",
    `      url "${macosIntel.downloadUrl}"`,
    `      sha256 "${macosIntel.sha256}"`,
    "    end",
    "  end",
    "",
    "  on_linux do",
    "    on_arm do",
    `      url "${linuxArm.downloadUrl}"`,
    `      sha256 "${linuxArm.sha256}"`,
    "    end",
    "    on_intel do",
    `      url "${linuxIntel.downloadUrl}"`,
    `      sha256 "${linuxIntel.sha256}"`,
    "    end",
    "  end",
  ].join("\n");
  writeFileSync(formulaPath, formula.replace(entries, replacement));
  console.log(release.version);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
