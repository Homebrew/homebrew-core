class Fallow < Formula
  desc "Codebase intelligence for TypeScript and JavaScript"
  homepage "https://docs.fallow.tools"
  url "https://github.com/fallow-rs/fallow/archive/refs/tags/v3.51.0.tar.gz"
  sha256 "e41699136f5b0cd9952e6fe967a73e680bb82c1134060831a2357736b483743b"
  license "MIT"
  head "https://github.com/fallow-rs/fallow.git", branch: "main"

  bottle do
    manifest_sha256 "f55e063f5e5f0a781ab3eca5fa86a38b316a5adfa06e8a1b6ba0511f5ccd759b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0d77cc4caf71242b3cb3175a8521a8db2a62e3ad69b601e9f58992dcac24629b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b189c783955efb691953b44ff29d77d41a055d420568e8722d2a4ef941a7fb86"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "18b8dfa2d82e690dc75d43ca0bcfbb5fefab5316095c6e661e04c734a69e2768"
    sha256 cellar: :any,                 arm64_linux:       "3a513bff32aea0fe5b329f1f73b85b2f649a3623b832d68b2431ab2a6657e82c"
    sha256 cellar: :any,                 x86_64_linux:      "a09f31f4b2946a77ec6e1acc484936f9f14f93b80f104309f44d70687fa202dd"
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
