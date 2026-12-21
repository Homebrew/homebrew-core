class BacklogMd < Formula
  desc "Markdown‑native Task Manager & Kanban visualizer for any Git repository"
  homepage "https://github.com/MrLesk/Backlog.md"
  url "https://github.com/MrLesk/Backlog.md/archive/refs/tags/v2.0.4.tar.gz"
  sha256 "234052e46886ee1fbf275e838bc852fe09c5a652dfd43ddecd58a21af51650df"
  license "MIT"

  bottle do
    manifest_sha256 "b120c878b967f3dffbeed749643530ef643350e9f7b2edecb5257882babddc24"
    sha256 arm64_golden_gate: "594280c454e703a35a1beb0fa32cb103c3ee61698c0787794d3d9c24b67a0fb0"
    sha256 arm64_tahoe:       "88a073375425720431a4497a2ebfc76c59c0332a47d32c511aa5d5d6493dd402"
    sha256 arm64_sequoia:     "77a4ad6f42eaa16cb7849226c113c04ddde14646396b2995bee2a611486c61fa"
    sha256 arm64_linux:       "fef302cbf612aa68866216b4f56cd8a5ac1eef7da8cc1bcf64a5b025c17f7f7f"
    sha256 x86_64_linux:      "d20f2c7b7a5d5f5f944abd854553d91e71a7c26511827fc25b9a8bbcd2c6211f"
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
