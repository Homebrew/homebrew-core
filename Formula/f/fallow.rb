class Fallow < Formula
  desc "Codebase intelligence for TypeScript and JavaScript"
  homepage "https://docs.fallow.tools"
  url "https://github.com/fallow-rs/fallow/archive/refs/tags/v3.56.0.tar.gz"
  sha256 "f9ada867581eb5556ac9ddb52dbe9f7ae024519c9da1ad9d2c710a86419d1dc5"
  license "MIT"
  head "https://github.com/fallow-rs/fallow.git", branch: "main"

  bottle do
    manifest_sha256 "11fd661f0ffd40f8c2f79c7ceff0d51eb85bffaece8aba50ca97009cb02745d0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "21051c02d86dcc0a14c5b1818140f56730ea50aa0e18a08a9d2d6e9f71a744a4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3322a003a507917bbd2c2d9711953c4a476089472e4518ab5f9a5b86adaefc59"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "333fd90e43d4a14c86625c2a9b0791552e1ff69cb48ad256254fd34f88833fb1"
    sha256 cellar: :any,                 arm64_linux:       "de8cbbbddf081f6958bbd3146eda484913bfdebc551e6b0dfb436ac52ff35ac8"
    sha256 cellar: :any,                 x86_64_linux:      "52d57f7afda45e79d1415a8e46b710a410be08248e8023a92262f3b44c4f8a54"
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
