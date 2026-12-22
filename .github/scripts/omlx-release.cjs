const { createHash } = require("node:crypto");
const { readFileSync, writeFileSync } = require("node:fs");

const caskPath = "Casks/omlx.rb";
const repo = "jundot/omlx";
const githubOrigin = "https://github.com";
const releasesApiUrl = `https://api.github.com/repos/${repo}/releases?per_page=30`;
const versionPattern = /^\d+(?:\.\d+)+$/;
const sha256Pattern = /^[a-f0-9]{64}$/;
const variants = [
  ["sequoia", "macos15-sequoia"],
  ["tahoe", "macos26-27"],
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
  const aParts = a.split(".").map(Number);
  const bParts = b.split(".").map(Number);
  const length = Math.max(aParts.length, bParts.length);
  for (let i = 0; i < length; i += 1) {
    const diff = (aParts[i] ?? 0) - (bParts[i] ?? 0);
    if (diff !== 0) return diff;
  }
  return 0;
}

function validateAsset(asset, version, tag, suffix) {
  if (!asset || typeof asset !== "object") {
    throw new Error(`Missing release asset metadata for ${suffix}`);
  }
  const { name, downloadUrl, sha256 } = asset;
  const expectedName = `oMLX-${version}-${suffix}.dmg`;
  const expectedUrl = `${githubOrigin}/${repo}/releases/download/${encodeURIComponent(tag)}/${expectedName}`;
  const url = new URL(downloadUrl);
  if (
    name !== expectedName || !sha256Pattern.test(sha256) ||
    url.origin !== githubOrigin || url.href !== expectedUrl
  ) {
    throw new Error(`Invalid oMLX release asset metadata for ${suffix}`);
  }
  return { name, downloadUrl, sha256 };
}

function validateRelease(release) {
  if (!release || typeof release !== "object") {
    throw new Error("Invalid oMLX release payload");
  }
  const { version, tag, assets } = release;
  if (
    typeof version !== "string" || !versionPattern.test(version) ||
    tag !== `v${version}` || !assets || typeof assets !== "object"
  ) {
    throw new Error("Invalid oMLX release version or tag");
  }
  const validatedAssets = {};
  for (const [key, suffix] of variants) {
    validatedAssets[key] = validateAsset(assets[key], version, tag, suffix);
  }
  return { version, tag, assets: validatedAssets };
}

function parseRelease(candidate) {
  if (!candidate || candidate.draft || candidate.prerelease) return null;
  const tag = candidate.tag_name;
  if (typeof tag !== "string") return null;
  const matched = tag.match(/^v(\d+(?:\.\d+)+)$/);
  if (!matched) return null;
  const version = matched[1];

  const releaseAssets = Array.isArray(candidate.assets) ? candidate.assets : [];
  const assets = {};
  for (const [key, suffix] of variants) {
    const expectedName = `oMLX-${version}-${suffix}.dmg`;
    const match = releaseAssets.find((item) => item?.name === expectedName);
    if (!match) return null;
    const digestMatch = typeof match.digest === "string"
      ? match.digest.match(/^sha256:([a-f0-9]{64})$/)
      : null;
    if (!digestMatch) return null;
    assets[key] = validateAsset(
      { name: match.name, downloadUrl: match.browser_download_url, sha256: digestMatch[1] },
      version,
      tag,
      suffix,
    );
  }

  return validateRelease({ version, tag, assets });
}

async function discover() {
  const response = await fetch(releasesApiUrl, {
    headers: githubHeaders("application/vnd.github+json"),
    signal: AbortSignal.timeout(15_000),
  });
  if (!response.ok) {
    throw new Error(`Could not fetch oMLX releases (HTTP ${response.status})`);
  }
  const releases = await response.json();
  if (!Array.isArray(releases)) {
    throw new Error("Unexpected oMLX releases response");
  }

  const candidates = releases
    .map(parseRelease)
    .filter(Boolean)
    .sort((a, b) => compareVersions(b.version, a.version));
  if (candidates.length === 0) {
    throw new Error("No complete stable oMLX release found");
  }
  return candidates[0];
}

async function verifyAsset(suffix, { downloadUrl, sha256 }) {
  const response = await fetch(downloadUrl, {
    headers: { "User-Agent": "xixu-me-homebrew-tap" },
    signal: AbortSignal.timeout(480_000),
  });
  if (!response.ok) {
    throw new Error(`Could not download oMLX DMG for ${suffix} (HTTP ${response.status})`);
  }

  const hash = createHash("sha256");
  for await (const chunk of response.body) hash.update(chunk);
  if (hash.digest("hex") !== sha256) {
    throw new Error(`SHA-256 mismatch for oMLX ${suffix}`);
  }
  console.error(`Verified oMLX ${suffix} SHA-256`);
}

async function main() {
  const mode = process.argv[2];
  if (!["discover", "verify", "bump"].includes(mode)) {
    throw new Error("Expected discover, verify or bump");
  }

  if (mode === "verify") {
    const release = validateRelease(JSON.parse(process.env.OMLX_RELEASE));
    await Promise.all(variants.map(([key, suffix]) => verifyAsset(suffix, release.assets[key])));
    return;
  }

  const cask = readFileSync(caskPath, "utf8");
  const entries = new RegExp(
    [
      '^  version "([^"]+)"',
      "",
      "  on_sequoia do",
      '    sha256 "[a-f0-9]{64}"',
      "",
      '    url "https://github\\.com/jundot/omlx/releases/download/v#\\{version\\}/oMLX-#\\{version\\}-macos15-sequoia\\.dmg"',
      "  end",
      "  on_tahoe :or_newer do",
      '    sha256 "[a-f0-9]{64}"',
      "",
      '    url "https://github\\.com/jundot/omlx/releases/download/v#\\{version\\}/oMLX-#\\{version\\}-macos26-27\\.dmg"',
      "  end$",
    ].join("\n"),
    "m",
  );
  const current = cask.match(entries)?.[1];
  if (!current || !versionPattern.test(current)) {
    throw new Error("Unexpected oMLX cask format");
  }

  const release = mode === "discover" ? await discover() : validateRelease(JSON.parse(process.env.OMLX_RELEASE));
  if (compareVersions(release.version, current) <= 0) {
    console.error(`oMLX ${current} is up to date`);
    return;
  }

  if (mode === "discover") {
    console.log(JSON.stringify(release));
    return;
  }

  const { sequoia, tahoe } = release.assets;
  const replacement = [
    `  version "${release.version}"`,
    "",
    "  on_sequoia do",
    `    sha256 "${sequoia.sha256}"`,
    "",
    '    url "https://github.com/jundot/omlx/releases/download/v#{version}/oMLX-#{version}-macos15-sequoia.dmg"',
    "  end",
    "  on_tahoe :or_newer do",
    `    sha256 "${tahoe.sha256}"`,
    "",
    '    url "https://github.com/jundot/omlx/releases/download/v#{version}/oMLX-#{version}-macos26-27.dmg"',
    "  end",
  ].join("\n");
  writeFileSync(caskPath, cask.replace(entries, replacement));
  console.log(release.version);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
