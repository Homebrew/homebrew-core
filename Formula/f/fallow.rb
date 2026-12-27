class Fallow < Formula
  desc "Codebase intelligence for TypeScript and JavaScript"
  homepage "https://docs.fallow.tools"
  url "https://github.com/fallow-rs/fallow/archive/refs/tags/v4.1.0.tar.gz"
  sha256 "87e9fe7bb81b5f38a0678fd311ec5501a76534c7d1dc6842759fb184d847689d"
  license "MIT"
  head "https://github.com/fallow-rs/fallow.git", branch: "main"

  # Upstream also pushes floating major version tags (e.g. `v4`).
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "b0d9711c430d5928f9fe985f867a1bb6a046f1ef087a637628ce94c67dc2b09f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c198aa26648a9d22830460383cb986d80dbdeec85e01ea9a5004ed700b7bbc39"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a4c9ac982dd0a9781c93666d86a8ad9a0c0cb88390d751da3d739bfdf07920f8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e5a7be342e78707642d2250121cb7b260cc7cfc90350f6084c95d81105bade58"
    sha256 cellar: :any,                 arm64_linux:       "fbcb43ce21fa14010f8a3bc1cc39911686bd0a78c62a4652d20dcc0a6f7d9bb8"
    sha256 cellar: :any,                 x86_64_linux:      "0a39110ed3187f57483b0b6556ff977a2f63bd43f96673377e802c6c01583e6d"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
    system "cargo", "fetch", *std_cargo_fetch_args, "--manifest-path", "tools/similar-code-sidecar/Cargo.toml"
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/cli")
    system "cargo", "install", *std_cargo_args(path: "tools/similar-code-sidecar")
  end

  test do
    (testpath/"package.json").write <<~JSON
      {
        "scripts": {
          "start": "node src/index.js"
        },
        "dependencies": {}
      }
    JSON

    (testpath/"node_modules").mkpath
    (testpath/"src").mkpath
    (testpath/"src/index.js").write <<~JS
      export const used = 1;
      console.log(used);
    JS
    (testpath/"src/unused.js").write <<~JS
      export const unused = 1;
    JS

    system "git", "init", "-q"

    output = JSON.parse(shell_output("#{bin}/fallow --format json --quiet --no-cache --fail-on-findings", 1))
    assert_equal 1, output.dig("dead_code", "summary", "unused_files")
    assert_kind_of Hash, output.fetch("duplication")
    assert_kind_of Numeric, output.dig("health", "vital_signs", "dead_file_pct")
    assert_match version.to_s, shell_output("#{bin}/fallow --version")

    status = JSON.parse(shell_output("#{bin}/fallow similar-code status --format json"))
    assert_equal version.to_s, status.fetch("companion_version")
  end
end
