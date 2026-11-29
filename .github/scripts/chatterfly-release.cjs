const { createHash } = require("node:crypto");
const { readFileSync, writeFileSync } = require("node:fs");

const caskPath = "Casks/chatterfly.rb";
const homepage = "https://chatterfly.tencent.com";
const cdn = "https://chatterfly.gtimg.com";
const versionPattern = /^\d{1,9}(?:\.\d{1,9})+$/;

function validateRelease(release) {
  const { version, url, fileName, sha256 } = release;
  const parsed = new URL(url);
  const expectedFileName = `Chatterfly_V${version}.zip`;
  if (
    !versionPattern.test(version) ||
    parsed.origin !== cdn ||
    parsed.href !== cdn + parsed.pathname ||
    !/^\/fe\/pkg\/\d{8,}\/Chatterfly_V\d+(?:\.\d+)+\.zip$/.test(parsed.pathname) ||
    fileName !== expectedFileName ||
    parsed.pathname.split("/").pop() !== expectedFileName ||
    (sha256 && !/^[a-f0-9]{64}$/.test(sha256))
  ) {
    throw new Error("Invalid Chatterfly download metadata");
  }
  return { version, url, fileName, sha256 };
}

async function discover() {
  const response = await fetch(homepage + "/changelog", {
    redirect: "error",
    signal: AbortSignal.timeout(30_000),
  });
  if (!response.ok) throw new Error("Could not fetch the Chatterfly changelog");
  const page = await response.text();
  const match = page.match(/__DOWNLOAD_CONFIG__\s*=\s*(\{.*?\})\s*;/s);
  if (!match) throw new Error("Chatterfly download config was not found");
  const config = JSON.parse(match[1]);
  return validateRelease({ ...config.mac, sha256: "" });
}

async function withSha256(release) {
  const response = await fetch(release.url, {
    redirect: "error",
    signal: AbortSignal.timeout(480_000),
  });
  if (!response.ok) throw new Error("Could not download Chatterfly");
  const hash = createHash("sha256");
  for await (const chunk of response.body) hash.update(chunk);
  return { ...release, sha256: hash.digest("hex") };
}

async function main() {
  const mode = process.argv[2];
  if (!["discover", "verify", "bump"].includes(mode)) {
    throw new Error("Expected discover, verify or bump");
  }

  const cask = readFileSync(caskPath, "utf8");
  const entries = /^  version "([^"]+)"\n  sha256 "([a-f0-9]{64})"\n\n  url "([^"]+)"/m;
  const current = cask.match(entries);
  if (!current || !versionPattern.test(current[1])) throw new Error("Unexpected Chatterfly cask format");

  if (mode === "verify") {
    const release = validateRelease(JSON.parse(process.env.CHATTERFLY_RELEASE));
    const verified = await withSha256(release);
    if (verified.sha256 !== release.sha256) throw new Error("SHA-256 mismatch for Chatterfly");
    return;
  }

  const discovered = mode === "discover" ? await discover() : validateRelease(JSON.parse(process.env.CHATTERFLY_RELEASE));
  if (discovered.version.localeCompare(current[1], "en", { numeric: true }) <= 0) {
    console.error("Chatterfly " + current[1] + " is up to date");
    return;
  }
  if (mode === "discover") {
    const release = await withSha256(discovered);
    console.log(JSON.stringify(release));
    return;
  }

  const replacement = [
    `  version "${discovered.version}"`,
    `  sha256 "${discovered.sha256}"`,
    "",
    `  url "${discovered.url}"`,
  ].join("\n");
  writeFileSync(caskPath, cask.replace(entries, replacement));
  console.log(discovered.version);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
