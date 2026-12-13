class Fallow < Formula
  desc "Codebase intelligence for TypeScript and JavaScript"
  homepage "https://docs.fallow.tools"
  url "https://github.com/fallow-rs/fallow/archive/refs/tags/v3.58.0.tar.gz"
  sha256 "3e882aad39fea20887680ed42d8aacf68426094e321e6dfda082b7146831577f"
  license "MIT"
  head "https://github.com/fallow-rs/fallow.git", branch: "main"

  bottle do
    manifest_sha256 "5d908c9866fbfb657eb163dfa9a993ad91c4f48d64b957f4f467c7b78761feed"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2ac6ab431484274de0c594e3909731494729e68b914f3a2e19024a4bf29e1a5c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b18672280459d30502077e564c548c1bdc3adb1acc3016f0ad3bfe995fa33a93"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cb5aa3cf330f9f3144348de4b67c1a7d8cf218ae06ffba89a8d72591edc249ee"
    sha256 cellar: :any,                 arm64_linux:       "529d84bf67a77ba2d6966887c9345f2c2a4c65698bb9cbb578ef4911cc84d758"
    sha256 cellar: :any,                 x86_64_linux:      "00d1853cec28be7a9befecf269311d9d2c8f22990a7325ce53b9ee22978a0272"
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

    output = JSON.parse(shell_output("#{bin}/fallow --format json --quiet --no-cache"))
    assert_equal 1, output.dig("check", "summary", "unused_files")
    assert_kind_of Hash, output.fetch("dupes")
    assert_kind_of Numeric, output.dig("health", "vital_signs", "dead_file_pct")
    assert_match version.to_s, shell_output("#{bin}/fallow --version")

    status = JSON.parse(shell_output("#{bin}/fallow similar-code status --format json"))
    assert_equal version.to_s, status.fetch("companion_version")
  end
end
