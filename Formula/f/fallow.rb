class Fallow < Formula
  desc "Codebase intelligence for TypeScript and JavaScript"
  homepage "https://docs.fallow.tools"
  url "https://github.com/fallow-rs/fallow/archive/refs/tags/v3.54.0.tar.gz"
  sha256 "b8f329837454408e0472b363d2aa9ba893c152e09298bb55f5fda798c1253eed"
  license "MIT"
  head "https://github.com/fallow-rs/fallow.git", branch: "main"

  bottle do
    manifest_sha256 "e29697e8ad9b0a6c5c452543e47b9a3d9bf34550b5ae3f38b359ea5de5398805"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "054e318fa0b5fb95ec1bffd92fb9b176adf57ceca5db24c1c66d1304de28c941"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "88694348664e638f731afc40c53af350677abf6d54b5ccae382974fccb7b119a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7ef8897b5eb52dba36d6bfa4ed89eb2607708cd6a16f9af59ea520c6a2210dba"
    sha256 cellar: :any,                 arm64_linux:       "30f98a3471cb2fa7474d261870b9468bbe3076c4363bbee586c4a4c30b68060b"
    sha256 cellar: :any,                 x86_64_linux:      "f631f7541486797e6fb2e01eb217f4b83fc34e35c3e89e733d57a11fdeb452e0"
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
