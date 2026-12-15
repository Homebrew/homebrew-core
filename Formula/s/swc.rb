class Swc < Formula
  desc "Super-fast Rust-based JavaScript/TypeScript compiler"
  homepage "https://swc.rs"
  url "https://github.com/swc-project/swc/archive/refs/tags/v1.16.31.tar.gz"
  sha256 "031e354d1062933cdf28d447b64325f236fe250a41bfd238025c7bd050ee9acc"
  license "Apache-2.0"
  head "https://github.com/swc-project/swc.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ebdc336bc2d49023263aea3f203ca324969d970fbe8ad8c3822443385cd884d4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "303b6ca6747f5c7041c79341217948b3e2d6a86b0b0920bff7296dcf6a353bec"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "eca78393180c1bd3668b79fe2848ac954f1a2ac3fbb2055a947b5fdc8b2d1e96"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ae7a2abb7dc56077782a471cc6c2ec2d65dfa6a5c447a328f83448927f8a976e"
    sha256 cellar: :any,                 arm64_linux:       "7bbc7a2ae3950cbaca5068c64fb2d6a9aea9b503b9aa94b752221f045ddb4ea7"
    sha256 cellar: :any,                 x86_64_linux:      "c1599e9bd41d12f41006d3a677b560e579c24f4f15a42df48c5709079f46b253"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    # `-Zshare-generics=y` flag is only supported on nightly Rust
    rm ".cargo/config.toml"

    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/swc_cli_impl")
  end

  test do
    (testpath/"test.js").write <<~JS
      const x = () => 42;
    JS

    system bin/"swc", "compile", "test.js", "--out-file", "test.out.js"
    assert_path_exists testpath/"test.out.js"

    output = shell_output("#{bin}/swc lint 2>&1", 134)
    assert_match "Lint command is not yet implemented", output
  end
end
