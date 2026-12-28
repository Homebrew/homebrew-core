class BacklogMd < Formula
  desc "Markdown‑native Task Manager & Kanban visualizer for any Git repository"
  homepage "https://github.com/MrLesk/Backlog.md"
  url "https://github.com/MrLesk/Backlog.md/archive/refs/tags/v2.1.1.tar.gz"
  sha256 "367734f8b5f4367976252f2a15d155b608addf38fedbd89e81a23b1de93d5bd4"
  license "MIT"

  bottle do
    manifest_sha256 "c3d3aab505be026cbc301ffd8f486aa1e9fcc57ab73bef05c14dda699fd29c65"
    sha256 arm64_golden_gate: "810e4e2e08384a9f6e47fd4dcfe6362483ceaa3c357eee1aa45fa9671ef4d910"
    sha256 arm64_tahoe:       "e74fb636b85a2179970c79423ff590e1a2e34e5e0c30c42395770f1743c61a35"
    sha256 arm64_sequoia:     "0f9aa6a3f63e6545ccba82df8573449435d1b843651d75b92de968acf8bfccd1"
    sha256 arm64_linux:       "7d3aad619ae2e7a2e93d49db5344b81dc6516c778c6e3017dd30ae03530f4a01"
    sha256 x86_64_linux:      "bd7f5a6403f6713c1533e9df0925cc9ecf2c16cd03a4e36edd009299fbbd1a70"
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
