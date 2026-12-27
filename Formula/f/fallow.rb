class Fallow < Formula
  desc "Codebase intelligence for TypeScript and JavaScript"
  homepage "https://docs.fallow.tools"
  url "https://github.com/fallow-rs/fallow/archive/refs/tags/v4.0.0.tar.gz"
  sha256 "ca204507d3e955893a0f861d3c72cc73f8a65417795cd947e79f8c4f12cb2f4a"
  license "MIT"
  head "https://github.com/fallow-rs/fallow.git", branch: "main"

  # Upstream also pushes floating major version tags (e.g. `v4`).
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "83d7f6302c8dd02aebde6d6e62b176f1e60feb24e2189741084293770784789d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ca326bd6669a9cc8d73323b276c5fff44f8f228df0bcdaf93969528d051a393d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cc69d47229cecade116dc7e7c3bf24de987b9d1e1d17110a87bc2d268475d878"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "80ce6e88d7bc389622d210c0f92ae1ee510878cc0ed40f9f5be24db8c44b2683"
    sha256 cellar: :any,                 arm64_linux:       "3bcb366a398a01711a1d9ddff9bfbdbbd088b537ca2c2114c65c0cae70e25eb7"
    sha256 cellar: :any,                 x86_64_linux:      "4c091ddfd269d8bbe6215a18e061912e0c417b762395967b1003c35ad2147ac5"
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

    output = JSON.parse(shell_output("#{bin}/fallow --format json --quiet --no-cache", 1))
    assert_equal 1, output.dig("dead_code", "summary", "unused_files")
    assert_kind_of Hash, output.fetch("duplication")
    assert_kind_of Numeric, output.dig("health", "vital_signs", "dead_file_pct")
    assert_match version.to_s, shell_output("#{bin}/fallow --version")

    status = JSON.parse(shell_output("#{bin}/fallow similar-code status --format json"))
    assert_equal version.to_s, status.fetch("companion_version")
  end
end
