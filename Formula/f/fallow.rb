class Fallow < Formula
  desc "Codebase intelligence for TypeScript and JavaScript"
  homepage "https://docs.fallow.tools"
  url "https://github.com/fallow-rs/fallow/archive/refs/tags/v4.3.0.tar.gz"
  sha256 "863c92938e91961f3cfae5c56ab0b0c3d955f30f88faf7426c8e94a652e1dfae"
  license "MIT"
  head "https://github.com/fallow-rs/fallow.git", branch: "main"

  # Upstream also pushes floating major version tags (e.g. `v4`).
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c9d4637a09a282634bcee472e4f1539ee66de8e733f86546649220f1da73d318"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "83920895c84da008393643b3957d7d0c43aaa3a546ef95e99a123c68264514ef"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f79238555358568420e927f5b902a36a47d0301be010dd32f52d12b3d2fc9b28"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "17fb8db56b1be8c51d13908b994e7ccaa8aab95874c020655858e88ee8504c25"
    sha256 cellar: :any,                 arm64_linux:       "8239c700304d0108eb89fc40ebc9ab30b19b02d4a7a35d764315e9b80fbc11f8"
    sha256 cellar: :any,                 x86_64_linux:      "cabbec850914ceaca2aa226264c2b7ea86f398d141320e269d08e6d5451cbd62"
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
