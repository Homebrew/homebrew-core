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
    manifest_sha256 "cdd1de952a269ddae300bea0ded0a179eb3ee9de7195696dd3ea47159f4d7476"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cb485057880123c533754783bce43f4567264565c0475322a8d44af938b8315c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b82dab15d7af49ba43ada9a1c7fb8bbfd5c0f121886ccf602bf5515a932cc38b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f9933634eb6af4b4292ab52e9362078ec6ad9e8aae4945d349a7adbeaa492435"
    sha256 cellar: :any,                 arm64_linux:       "e29e381cf76edcedf4765f556c725e38dcb7f43dc839089bf100356a42486645"
    sha256 cellar: :any,                 x86_64_linux:      "b5b9ac37122397ead34fb7ca52ffbe34e7905af422e700234d8b4403542dc56a"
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
