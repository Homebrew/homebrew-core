class Fallow < Formula
  desc "Codebase intelligence for TypeScript and JavaScript"
  homepage "https://docs.fallow.tools"
  url "https://github.com/fallow-rs/fallow/archive/refs/tags/v3.53.0.tar.gz"
  sha256 "06f1a18f290718f92ac1237bb78568f4ce0da9e0bdcfb55cff661532911efd8d"
  license "MIT"
  head "https://github.com/fallow-rs/fallow.git", branch: "main"

  bottle do
    manifest_sha256 "07e6da2106e87dd76ad0ae7934094c6d87ea96c4e33839f8656bedd047a15984"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fd563bcca758a989450175c47ea793fda06eb0341caf3a1df61eaef4d86bf817"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c4e6829b9eddb611d8ca6b03f1c40e01a4e0cc8223282dc43fb1a7bc161ff7f7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "809e6215a7afa61f6ae772919ccaa871eda3f85dc11a34a2a14f528fad3d1230"
    sha256 cellar: :any,                 arm64_linux:       "2e90b3151fb1a58bcc1c1d65dfe2a8f86b9852cc45c4bd6fd52eddcade31dc22"
    sha256 cellar: :any,                 x86_64_linux:      "d36723bfb880bba1b9434ef52098f95f8d34344bb006650e5f89f0a56ae410e5"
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
