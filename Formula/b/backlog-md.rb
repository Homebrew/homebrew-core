class BacklogMd < Formula
  desc "Markdown‑native Task Manager & Kanban visualizer for any Git repository"
  homepage "https://github.com/MrLesk/Backlog.md"
  url "https://github.com/MrLesk/Backlog.md/archive/refs/tags/v2.1.1.tar.gz"
  sha256 "367734f8b5f4367976252f2a15d155b608addf38fedbd89e81a23b1de93d5bd4"
  license "MIT"

  bottle do
    manifest_sha256 "1a82d835363a454c0a3d8d927223c289c70175fc7a483de5ae9ea8174c07fb7b"
    sha256 arm64_golden_gate: "95ddb1aa50a61544cfc39e30f02b102d583ecab66e51139c4c6398401cdc6a7e"
    sha256 arm64_tahoe:       "006484698aa7457cc6db5d100e7352ec4862cad26d3a32a4429f895433e8d655"
    sha256 arm64_sequoia:     "2c4d716ec80e9cbb21eaac78e9e5e878622189894820628c136dfa8cb815f66d"
    sha256 arm64_linux:       "a1ff6a2fc60b3ae7cab57353a22f616577fda234a83fa3812c49881f81b01479"
    sha256 x86_64_linux:      "dab4c3212195ce29fc9208d46a5962052ce2316bf75a7e54542feebf00d3c471"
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
