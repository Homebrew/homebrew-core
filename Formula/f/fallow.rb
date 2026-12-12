class Fallow < Formula
  desc "Codebase intelligence for TypeScript and JavaScript"
  homepage "https://docs.fallow.tools"
  url "https://github.com/fallow-rs/fallow/archive/refs/tags/v3.57.0.tar.gz"
  sha256 "8339a8e598f0803b726457fe0da0cab852831cbfc3ec7efe57e49e264acc5a07"
  license "MIT"
  head "https://github.com/fallow-rs/fallow.git", branch: "main"

  bottle do
    manifest_sha256 "e8726db3b38ded622f9b20c68cb4882e059fa8faf9a00eb1aebe46a4a0b738e3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e0c1aec7f946265f69b3efa485c7df2d2aea16fe03dbc000a393003a8757991d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "605ca889afe34725a303b364b2cad09ff8b28cb4edb65f7a8a607e2af43f45bf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cffa45fd40ad1301b6f28add051aba9be747117b4cb6c2ec798ff501df7c57cc"
    sha256 cellar: :any,                 arm64_linux:       "990656e70620ce9a08b1354629cd39414f18e6b1103f8e15f083a3bfc1258b37"
    sha256 cellar: :any,                 x86_64_linux:      "7bcdad0e3f1cbc23de20df262229c28ed2b7d5579c6a6da82b212872812323d8"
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
