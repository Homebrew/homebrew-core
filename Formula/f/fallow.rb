class Fallow < Formula
  desc "Codebase intelligence for TypeScript and JavaScript"
  homepage "https://docs.fallow.tools"
  url "https://github.com/fallow-rs/fallow/archive/refs/tags/v3.55.0.tar.gz"
  sha256 "926656716bf4aea5428c36382967036bb7e34ecf3f2f5ce7464b407c95d4e755"
  license "MIT"
  head "https://github.com/fallow-rs/fallow.git", branch: "main"

  bottle do
    manifest_sha256 "0f404d435202a9b125cbf94a3a2521348441f2f14b7595b34cee6bf3099fc233"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2ec2005fb850b2cdc38855249e659e99a3e86fc128e4f7f6ccfc3860d9cd164f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "013c10404938ad0355f9b4e3c119fe571d6d115fa88c353390aa32d70e360c17"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6cbf4cf1aab778aa5da73320aa21163e9197a405f6c6eed4444c6f6435403c33"
    sha256 cellar: :any,                 arm64_linux:       "63a588f6e1c2204474e4aadd19300f23fed38c3d5e35b9d95d3a08d129c1cfb3"
    sha256 cellar: :any,                 x86_64_linux:      "27e9a0d3fd56f45b7f21a4a63d7702be187adf22e05ef9fd87c5b2024c384c99"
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
