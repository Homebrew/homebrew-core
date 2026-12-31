class Fallow < Formula
  desc "Codebase intelligence for TypeScript and JavaScript"
  homepage "https://docs.fallow.tools"
  url "https://github.com/fallow-rs/fallow/archive/refs/tags/v4.2.0.tar.gz"
  sha256 "ed99dd5dad42e758cdef7405abc33106449b960582a1614b400694ad3ded67b9"
  license "MIT"
  head "https://github.com/fallow-rs/fallow.git", branch: "main"

  # Upstream also pushes floating major version tags (e.g. `v4`).
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "6990a3451379eb2d28dd387c142560c2ef143d7acff560f8bd6a7ee8d04352b2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "761e5afc047a71b07760158f531618e96f45e4df5e72ed1dddef557f2315bb62"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9cf546429df874ec54118cb4136e25a8a471d6cafa15a7a5f1e93998187fe65e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d0305681c9ac2c706e605a69fdba60de96ed108e9295aa484a5ad5bf44ac912a"
    sha256 cellar: :any,                 arm64_linux:       "8de0e33e28ccce570b734e8d77539ced0c25e148be1de8410e4e77c1fd8cbf07"
    sha256 cellar: :any,                 x86_64_linux:      "3bf3edb9c6ce397d6a9f81feb937852cb6e9a34f19e5206cfc016be16ae2ce20"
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
