class Swc < Formula
  desc "Super-fast Rust-based JavaScript/TypeScript compiler"
  homepage "https://swc.rs"
  url "https://github.com/swc-project/swc/archive/refs/tags/v1.16.30.tar.gz"
  sha256 "2172d230894423328867d04af3b2075c8b9a49e1ab5fc4f9714d19c67cf05e62"
  license "Apache-2.0"
  head "https://github.com/swc-project/swc.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "85235ec471a10c42b4d2f42a6a2f9c97ebe2b05b42e8669b500c341809c3ae20"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3b5e79740b32637bc68fb033dec30b1404f7b9e1c632692f79d7e9faf39a7e7a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4fdc382f9a5b9805d4620e5fc064a6d0303484fc5e4914a6b0477f6258c45be2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2686631c1313828b460bdba6c62541ca924c13052c19def7388b0c29cd83f468"
    sha256 cellar: :any,                 arm64_linux:       "3baaa21cc9608dbf05b2c5e4753124bfc4acd92a3b6121894e6b0f750cfc0349"
    sha256 cellar: :any,                 x86_64_linux:      "6e0d0194fec772b40954b87adb2eb5868e8d8f17d2adb25d6861b0a821477457"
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
