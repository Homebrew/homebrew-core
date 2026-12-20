class BacklogMd < Formula
  desc "Markdown‑native Task Manager & Kanban visualizer for any Git repository"
  homepage "https://github.com/MrLesk/Backlog.md"
  url "https://github.com/MrLesk/Backlog.md/archive/refs/tags/v2.0.2.tar.gz"
  sha256 "b61cf6b0fd5ccca8483dfe8251db634cd9c31d49f4f9ac2f2872d3f933170474"
  license "MIT"

  bottle do
    manifest_sha256 "38bd8e49abef99f751751bceea963138fa91b70c234e8fbb8494ef1f08e82963"
    sha256 arm64_golden_gate: "0c423eb7dde98facf204b9b1103344283519a2079477059ad1c2cc65abfd07fd"
    sha256 arm64_tahoe:       "f750c84c5d6adf7ddb4156601a7cac518ad3675bfa91c77bcca09f61fe760b59"
    sha256 arm64_sequoia:     "a7a8fe68e45190349f9fcf2739b422a62c0cca1cec4190ed1a3d4db8673f0c0b"
    sha256 arm64_linux:       "8cc24a10220cefde5c3c1e05dc8a194a480430a80a8cfcaac42fccffea427ebf"
    sha256 x86_64_linux:      "2e995d5af3d70e130f0107caa9edf094b375af5ed2c9f7a8f1b328ed42cf3efb"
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
