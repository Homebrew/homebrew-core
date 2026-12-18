class Fallow < Formula
  desc "Codebase intelligence for TypeScript and JavaScript"
  homepage "https://docs.fallow.tools"
  url "https://github.com/fallow-rs/fallow/archive/refs/tags/v3.59.0.tar.gz"
  sha256 "e073357e5fadecd8616f3605450f50a7cff79ea93714850c3117bcbf97d685f0"
  license "MIT"
  head "https://github.com/fallow-rs/fallow.git", branch: "main"

  bottle do
    manifest_sha256 "bb4ef81bc5a12dc67d4ccfc72db8de0fc51312dae5afdf62c61c7362849ad417"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7538a884cfb105db6f17f4f190572a06f2b2634edcf82b9babd6f43c8b4636ff"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e63e895425a9ee33b232d6bfb85eb6c4a620d2831d4b1926222b37fe2eb1e3b1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "26974dfe9e3ae136b98de30f49952467e5eb24c5dcdaa4543a5fdac2ed906da2"
    sha256 cellar: :any,                 arm64_linux:       "903075192d8a540c0eb29bcfaeb19038e55dd411577a13105e7c18eb67970ffa"
    sha256 cellar: :any,                 x86_64_linux:      "243e6924d45d2179c5cd6a84ab2130f5a0b4b4950fd1dea9f4a3a2c1353639c3"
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
