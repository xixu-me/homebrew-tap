const { createHash } = require("node:crypto");
const { readFileSync, writeFileSync } = require("node:fs");
const { isIPv4 } = require("node:net");

const caskPath = "Casks/oppo-connect.rb";
const homepage = "https://connect.oppo.com";
const cdn = "https://pc-assistant-cn.allawnfs.com";
const versionPattern = /^\d{1,9}\.\d{1,9}\.\d{1,9}$/;
const downloads = [
  ["arm64", "下载 Apple 芯片版"],
  ["x64", "下载 Intel 芯片版"],
];

function validateDownload(download, arch) {
  const { version, downloadUrl, sha256, publishRegion } = download;
  const url = new URL(downloadUrl);
  const path = url.pathname.match(
    /^\/uploads\/web\/dmg\/(?:\d{2,4}\/)+OppoConnect_(\d+\.\d+\.\d+)_(arm64|x64)_domestic_\d+_[a-f0-9]+\.dmg$/,
  );
  if (
    !versionPattern.test(version) || publishRegion !== "CN" ||
    !/^[a-f0-9]{64}$/.test(sha256) || url.origin !== cdn ||
    url.href !== cdn + url.pathname || path?.[1] !== version || path?.[2] !== arch
  ) {
    throw new Error("Invalid OPPO download metadata for " + arch);
  }
  return { version, downloadUrl, sha256, publishRegion };
}

function validateRelease(release) {
  const arm64 = validateDownload(release.arm64, "arm64");
  const x64 = validateDownload(release.x64, "x64");
  if (arm64.version !== x64.version) {
    throw new Error("OPPO lists different versions for Apple Silicon and Intel");
  }
  return { arm64, x64 };
}

const dnsSubnets = ["223.5.5.0/24", "119.29.29.0/24"];
const maxCandidateAddresses = 4;

async function resolveChinaAddresses(host) {
  // OPPO uses split DNS. The same hostname serves the international site from GitHub's default resolver.
  const addresses = [];
  const seen = new Set();
  const errors = [];

  for (const subnet of dnsSubnets) {
    const dnsUrl = new URL("https://dns.google/resolve");
    // Use public mainland resolver subnets as regional DNS hints.
    dnsUrl.search = new URLSearchParams({ name: host, type: "A", edns_client_subnet: subnet });
    try {
      const dnsResponse = await fetch(dnsUrl, { signal: AbortSignal.timeout(15_000) });
      if (!dnsResponse.ok) {
        errors.push(`ECS ${subnet}: HTTP ${dnsResponse.status}`);
        continue;
      }
      const dns = await dnsResponse.json();
      if (dns.Status !== 0) {
        errors.push(`ECS ${subnet}: DNS status ${dns.Status}`);
        continue;
      }
      for (const answer of dns.Answer ?? []) {
        if (
          answer.name === host + "." && answer.type === 1 &&
          isIPv4(answer.data) && !seen.has(answer.data)
        ) {
          seen.add(answer.data);
          addresses.push(answer.data);
          if (addresses.length >= maxCandidateAddresses) return addresses;
        }
      }
    } catch (error) {
      errors.push(`ECS ${subnet}: ${error.message}`);
    }
  }

  if (addresses.length === 0) {
    throw new Error(
      "No address for the OPPO China site" + (errors.length ? ` (${errors.join("; ")})` : ""),
    );
  }
  return addresses;
}

async function discoverWithAddress(host, address) {
  const { chromium } = require("playwright-core");
  const browser = await chromium.launch({
    channel: "chrome",
    args: ["--host-resolver-rules=MAP " + host + " " + address],
  });
  try {
    const release = {};
    for (const [arch, label] of downloads) {
      const page = await browser.newPage({
        viewport: { width: 1460, height: 1000 },
        locale: "zh-CN",
        acceptDownloads: false,
      });
      page.setDefaultTimeout(45_000);
      const failedScripts = [];
      page.on("requestfailed", (request) => {
        if (request.resourceType() === "script") {
          failedScripts.push(new URL(request.url()).pathname + ": " + request.failure()?.errorText);
        }
      });
      // Let OPPO make its signed request and keep the page open while reading the response.
      await page.route("**/*", (route) => {
        const request = route.request();
        const url = new URL(request.url());
        if (url.origin === cdn && url.pathname.endsWith(".dmg")) return route.fulfill({ status: 204 });
        if (["font", "image", "media"].includes(request.resourceType())) return route.abort();
        return route.continue();
      });
      try {
        await page.goto(homepage + "/zh-CN#/pc", { waitUntil: "domcontentloaded" });
        await page.getByText("下载 macOS 版", { exact: true }).first().click();
      } catch (error) {
        const url = new URL(page.url());
        const title = await page.title().catch(() => "");
        const text = await page.locator("body").innerText({ timeout: 2000 }).catch(() => "");
        console.error("OPPO download page:", JSON.stringify({
          address,
          url: url.origin + url.pathname + url.hash,
          title,
          text: text.slice(0, 500),
        }));
        if (failedScripts.length) console.error("Failed OPPO scripts:", failedScripts);
        throw error;
      }
      const [response] = await Promise.all([
        page.waitForResponse((candidate) => {
          const url = new URL(candidate.url());
          return url.origin === homepage && url.pathname === "/api/v2/updatePackage/queryUrl" &&
            candidate.request().method() === "GET";
        }),
        page.getByText(label, { exact: true }).click(),
      ]);
      const result = await response.json();
      if (!response.ok() || result.code !== 200 || !result.data) {
        throw new Error("OPPO did not return download metadata for " + arch);
      }
      release[arch] = validateDownload(result.data, arch);
      await page.close();
    }
    return validateRelease(release);
  } finally {
    await browser.close();
  }
}

async function discover() {
  const host = new URL(homepage).hostname;
  const addresses = await resolveChinaAddresses(host);
  const attempts = addresses.length === 1 ? [addresses[0], addresses[0]] : addresses;

  let lastError;
  for (let i = 0; i < attempts.length; i += 1) {
    const address = attempts[i];
    try {
      return await discoverWithAddress(host, address);
    } catch (error) {
      lastError = error;
      console.error(`OPPO discover attempt ${i + 1}/${attempts.length} via ${address} failed: ${error.message}`);
      if (i + 1 < attempts.length) {
        await new Promise((resolve) => setTimeout(resolve, 3_000));
      }
    }
  }
  throw lastError;
}

async function verifyDownload(arch, { downloadUrl, sha256 }) {
  const response = await fetch(downloadUrl, {
    headers: { Referer: homepage + "/" },
    redirect: "error",
    signal: AbortSignal.timeout(480_000),
  });
  if (!response.ok) throw new Error("Could not download OPPO Connect for " + arch);

  const hash = createHash("sha256");
  for await (const chunk of response.body) hash.update(chunk);
  if (hash.digest("hex") !== sha256) throw new Error("SHA-256 mismatch for OPPO Connect " + arch);
  console.error("Verified OPPO Connect " + arch + " SHA-256");
}

async function main() {
  const mode = process.argv[2];
  if (!["discover", "verify", "bump"].includes(mode)) throw new Error("Expected discover, verify or bump");

  if (mode === "verify") {
    const release = validateRelease(JSON.parse(process.env.OPPO_RELEASE));
    await Promise.all(Object.entries(release).map(([arch, download]) => verifyDownload(arch, download)));
    return;
  }

  const cask = readFileSync(caskPath, "utf8");
  const entries = /^  version "([^"]+)"\n  sha256 arm:   "[a-f0-9]{64}",\n         intel: "[a-f0-9]{64}"\n\n  download_url = if arch == "arm64"\n    "[^"\n]+"\n  else\n    "[^"\n]+"\n  end$/m;
  const current = cask.match(entries)?.[1];
  if (!versionPattern.test(current)) throw new Error("Unexpected OPPO Connect cask format");

  const release = mode === "discover" ? await discover() : validateRelease(JSON.parse(process.env.OPPO_RELEASE));
  const { arm64, x64 } = release;
  if (arm64.version.localeCompare(current, "en", { numeric: true }) <= 0) {
    console.error("OPPO Connect " + current + " is up to date");
    return;
  }

  if (mode === "discover") {
    console.log(JSON.stringify(release));
    return;
  }

  const replacement = [
    '  version "' + arm64.version + '"',
    '  sha256 arm:   "' + arm64.sha256 + '",',
    '         intel: "' + x64.sha256 + '"',
    "",
    '  download_url = if arch == "arm64"',
    '    "' + arm64.downloadUrl + '"',
    "  else",
    '    "' + x64.downloadUrl + '"',
    "  end",
  ].join("\n");
  writeFileSync(caskPath, cask.replace(entries, replacement));
  console.log(arm64.version);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
