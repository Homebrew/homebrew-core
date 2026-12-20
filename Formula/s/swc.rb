class Swc < Formula
  desc "Super-fast Rust-based JavaScript/TypeScript compiler"
  homepage "https://swc.rs"
  url "https://github.com/swc-project/swc/archive/refs/tags/v1.16.32.tar.gz"
  sha256 "d0deae94159fa9a11d2b55a6734db2210c18e76a716540ec043d13e1185d39b5"
  license "Apache-2.0"
  head "https://github.com/swc-project/swc.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "f5258e84ff19ec3aeb1331ab2bedcff734f40ed1b17736a6cf16c14ba7bf19bb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7c8a3ea4a77599c140cfce5c0cf26b4e7f079be2503b0a06ff01add835993683"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "14ed95b5b23d542538bca6f372e0afcb7e486aa9fd3df4c7a09702dc22654d7e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d71963de92b539c3ef7946eda02ca1006e25117f267ccb6827e3eabf1f2ed5f6"
    sha256 cellar: :any,                 arm64_linux:       "e26c6b76acd13869e4a8db2392316d61ead7dfd4123655f7662696faf12e0f11"
    sha256 cellar: :any,                 x86_64_linux:      "92c76d965962f221ce4363ebe423e79e84968120f60549a91b19c454cf0cf81b"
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
