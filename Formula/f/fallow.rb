class Fallow < Formula
  desc "Codebase intelligence for TypeScript and JavaScript"
  homepage "https://docs.fallow.tools"
  url "https://github.com/fallow-rs/fallow/archive/refs/tags/v3.59.1.tar.gz"
  sha256 "858a28c4c336ea085891d8f3a5d61cc850f4bd2ff00a865b608a674bb6fbb753"
  license "MIT"
  head "https://github.com/fallow-rs/fallow.git", branch: "main"

  bottle do
    manifest_sha256 "cd254378c065a66f12d66ade53bd0398fd176e27e508b223f3124fa2e1578bf3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "76ac9f5f4481041bbb163ba8913fc6892091b1987a57c19e729aa919b9065562"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "551cead35a3cef4f4747c8f7c3eb2249ec4f4dafeb8f4507441c8d984748f9e2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4547606f521e53671375d79940df65eab9c5fc51f58a12d272bc8cd68141af28"
    sha256 cellar: :any,                 arm64_linux:       "b4e7b4cf3b002bb5d8eb366057ee9e12ebde79617fa4588d91a22327e3548eff"
    sha256 cellar: :any,                 x86_64_linux:      "9e6b69ac0c3ce8725823a5c4c0dbb45b9737d081b2961067555255274e81c315"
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
