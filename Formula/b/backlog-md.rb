class BacklogMd < Formula
  desc "Markdown‑native Task Manager & Kanban visualizer for any Git repository"
  homepage "https://github.com/MrLesk/Backlog.md"
  url "https://github.com/MrLesk/Backlog.md/archive/refs/tags/v2.0.4.tar.gz"
  sha256 "234052e46886ee1fbf275e838bc852fe09c5a652dfd43ddecd58a21af51650df"
  license "MIT"

  bottle do
    manifest_sha256 "5a9d5966b9d6e4b36ec1ae9c98bde9260dbda9c0885178b9f247fa33f97c3852"
    sha256 arm64_golden_gate: "e1ac6d4032b41970270cda583bae55ac3f687548ea91e09630d0c77a532e5d2d"
    sha256 arm64_tahoe:       "f53a55602421c969f0542f1ca97ad9a7a2d15d30597bd60e8a50142de305fc09"
    sha256 arm64_sequoia:     "78246755e3cdf4e0df9abb844116efb997adac46846222c2c600bf309cb3b266"
    sha256 arm64_linux:       "96934dc3af91a61d95c8d51b4e98f05cdae86b2a408292cfd74678a07ce69ae2"
    sha256 x86_64_linux:      "11d683d0b2e16749d0201378124063ad92a62bac419967398722d919adcf7460"
  end

  depends_on "bun" => :build

  on_linux do
    # `bun build --compile` embeds the runtime, so the output inherits bun's ICU linkage.
    depends_on "icu4c@79"
  end

  deny_network_access!

  def fetch
    system "bun", "install", "--frozen-lockfile", "--ignore-scripts"
  end

  def install
    if OS.linux?
      bun_icu = Formula["bun"].dep("icu4c").to_formula
      icu = dep("icu4c").to_formula

      odie "Update icu4c dependency!" if bun_icu.name != icu.name
    end

    # Upstream injects the version at release time; the tagged `package.json` lags.
    ENV["BACKLOG_BUILD_VERSION"] = version.to_s

    # Not `bun run build`: that resolves `bun` from `node_modules/.bin`, and
    # `bun build --compile` embeds whichever runtime ran the build.
    system "bun", "scripts/build.ts"

    bin.install "dist/backlog"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/backlog --version")

    system "git", "init"
    system bin/"backlog", "init", "--defaults", "foobar"
    assert_path_exists testpath/"backlog"
  end
end
