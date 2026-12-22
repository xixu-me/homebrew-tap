#!/usr/bin/env bash
set -euo pipefail

: "${BASE_SHA:?Pull request base SHA is required}"
: "${TAP_NAME:?Tap name is required}"
: "${RUNNER_TEMP:?Runner temporary directory is required}"

changed_casks=$(mktemp "$RUNNER_TEMP/changed-casks.XXXXXX")
cask_appdir=$(mktemp -d "$RUNNER_TEMP/cask-apps.XXXXXX")
trap 'rm -f "$changed_casks"; rm -rf "$cask_appdir"' EXIT

# The PR merge checkout includes both the base and the proposed changes.
# Disable rename detection so the destination of a renamed cask is tested.
git diff --name-only --no-renames --diff-filter=AM -z "$BASE_SHA" HEAD \
  -- ':(glob)Casks/**/*.rb' > "$changed_casks"

while IFS= read -r -d '' cask_file; do
  cask_name="${cask_file##*/}"
  cask_name="${cask_name%.rb}"
  qualified_cask="$TAP_NAME/$cask_name"
  # Enumerate every distinct supported (os, arch) variant so multi-macOS and
  # multi-arch casks have all download URLs and SHA-256 checksums audited and
  # fetched, while still only installing on the runner's native platform.
  variants=$(brew ruby -r cask/cask_loader -e '
    qualified = ARGV.fetch(0)
    native_tag = Utils::Bottles.tag
    native_os = native_tag.system
    native_arch = (native_tag.arch == :arm64) ? :arm : :intel

    native_cask = Cask::CaskLoader.load(qualified)
    if native_cask.disabled?
      puts "disabled\t\t"
      exit 0
    end

    oses = [native_os] + (MacOSVersion::SYMBOLS.keys - [native_os]) + [:linux]
    arches = [native_arch] + (%i[arm intel] - [native_arch])
    seen = {}

    oses.each do |os|
      arches.each do |arch|
        Homebrew::SimulateSystem.with(os: os, arch: arch) do
          cask = Cask::CaskLoader.load(qualified)
          next if cask.disabled?

          tag_arch = (arch == :arm) ? :arm64 : :x86_64
          next unless cask.platform_supported?(Utils::Bottles::Tag.new(system: os, arch: tag_arch))
          next if cask.url.nil?

          key = [cask.url.to_s, cask.sha256.to_s]
          is_native = (os == native_os && arch == native_arch)
          seen[key] ||= [is_native ? "native" : "simulated", os, arch]
        end
      end
    end

    if seen.empty?
      puts "unsupported\t\t"
    else
      seen.each_value { |kind, os, arch| puts "#{kind}\t#{os}\t#{arch}" }
    end
  ' -- "$qualified_cask")

  native_installable=false
  while IFS=$'\t' read -r kind variant_os variant_arch; do
    [[ -n "$kind" ]] || continue
    case "$kind" in
      disabled | unsupported)
        brew audit --cask --strict "$qualified_cask"
        echo "Skipping installation of $qualified_cask: $kind"
        continue 2
        ;;
      native)
        native_installable=true
        brew audit --cask --strict --online "$qualified_cask"
        brew fetch --cask "$qualified_cask"
        ;;
      simulated)
        echo "Auditing and fetching $qualified_cask for ${variant_os}/${variant_arch}"
        brew audit --cask --strict --online --os="$variant_os" --arch="$variant_arch" "$qualified_cask"
        brew fetch --cask --os="$variant_os" --arch="$variant_arch" "$qualified_cask"
        ;;
    esac
  done <<< "$variants"

  if [[ "$native_installable" == true ]]; then
    brew install --cask --appdir="$cask_appdir" "$qualified_cask"
    brew uninstall --cask "$qualified_cask"
  else
    echo "Skipping installation of $qualified_cask: unsupported platform"
  fi
done < "$changed_casks"
