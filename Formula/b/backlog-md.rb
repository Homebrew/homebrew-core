class BacklogMd < Formula
  desc "Markdown‑native Task Manager & Kanban visualizer for any Git repository"
  homepage "https://github.com/MrLesk/Backlog.md"
  url "https://github.com/MrLesk/Backlog.md/archive/refs/tags/v2.0.0.tar.gz"
  sha256 "ee983350e30ddd1c15505943e25787f425ffd8976b57df3285f6d2242846883c"
  license "MIT"

  bottle do
    manifest_sha256 "556bbeca32f44204639a27763784eeb50551ada3c25ba2b10110cd3c3a72b70d"
    sha256 arm64_golden_gate: "58f565c87ba38ca33b687e3d3e430dfd42f230c3aee3362c47e01a2178c494d0"
    sha256 arm64_tahoe:       "8ffeb9e61f751a734b0d08b4fc7c6b85f61873154baab346aea7bcef85d3abcc"
    sha256 arm64_sequoia:     "969456c9fae23439f30cc6f24f7e6a71973fd3043c7f06f00564af62b79efa2e"
    sha256 arm64_linux:       "9186514d2dac2ff9d3aa29d01e221bd749ffdc5f9ccd6b1df647c9b0db7fe833"
    sha256 x86_64_linux:      "42996a29f43c177bf7bd86a7c554b8d234fcdd9078584cd766bb0c6f1c911960"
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
