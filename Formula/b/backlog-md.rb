class BacklogMd < Formula
  desc "Markdown‑native Task Manager & Kanban visualizer for any Git repository"
  homepage "https://github.com/MrLesk/Backlog.md"
  url "https://github.com/MrLesk/Backlog.md/archive/refs/tags/v2.0.5.tar.gz"
  sha256 "f5ae3ce0e47587571368316c68fbab1e4f9f62c788d00f013f964bf3be8c155c"
  license "MIT"

  bottle do
    manifest_sha256 "6cdeb553e3b6afffe412e9bc451b909c174f2e0c86d27d45497baca62ed826b0"
    sha256 arm64_golden_gate: "9a6e7525b984471280834635facc29fefcdaad5a9272b2f363e5c8d7d0bd71a9"
    sha256 arm64_tahoe:       "951715dd07ab91f9a899c3b521b7056237b0b0a3e3d2332d590f5a25cf937b59"
    sha256 arm64_sequoia:     "5be39a259003919b78388c0c5b5af886dbfb2531c887cfe5b927d563b49533c3"
    sha256 arm64_linux:       "2d7b97132d099bb0b7b372c2a35d11b6854b58ddf1aff0d867b349a94fef0ec2"
    sha256 x86_64_linux:      "87163f16a02e0f60bba546a781d8fa312ee3ada03d09c0bee3c3acde70bdb65e"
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
