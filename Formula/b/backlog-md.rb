class BacklogMd < Formula
  desc "Markdown‑native Task Manager & Kanban visualizer for any Git repository"
  homepage "https://github.com/MrLesk/Backlog.md"
  url "https://github.com/MrLesk/Backlog.md/archive/refs/tags/v2.0.6.tar.gz"
  sha256 "67261af33e3cb1447278f18959ce2cb87ce83eebe73095d1ac41c353251acd24"
  license "MIT"

  bottle do
    manifest_sha256 "4ec389e3d6e13b28af72919aa1730c8bbf40947ce2da54e5b15819f97ac4e464"
    sha256 arm64_golden_gate: "5fb6a5cd215b07a594e7e75487570e35f79e1c3c70dbea138772f519248806eb"
    sha256 arm64_tahoe:       "89c697d4a1c48df76683805c03072cf075db9df617120240ae4260a6f7ebfc23"
    sha256 arm64_sequoia:     "4b1816b2d5afe354f6d71a191289be869d4b3e954b122bb11c64c6a17e5f4c28"
    sha256 arm64_linux:       "a4a02bf51ce48978fddecccbd6362a5da659cef705f53eeffc1d857bf53bb7ae"
    sha256 x86_64_linux:      "e0f9a5af57a34906ae0a2fc3fec4c5b4d090610e77cf2b4746e90e8b71b1b396"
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
