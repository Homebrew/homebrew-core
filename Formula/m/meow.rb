class Meow < Formula
  desc "High-performance, rule-based tunneling proxy kernel"
  homepage "https://meow-rs.github.io/meow-rs/"
  url "https://github.com/meow-rs/meow-rs/archive/refs/tags/v0.31.0.tar.gz"
  sha256 "552e6f3272dc0696cffad52cf0f7aebd8d6b3dc0345ca081b29645c9511b1ce0"
  license "MIT"
  head "https://github.com/meow-rs/meow-rs.git", branch: "main"

  bottle do
    manifest_sha256 "24a89e813c1a63c199abcfecbfc8a2c1ccd9a14fac0f3b8459c9846b48e0cb90"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "97a4bdd3ec3861683b99a0b584da9b7bd2dcd1e0c6e64e3f04aa05670bb60ac1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bb7c362f3c4c81981387eda66d1b49d65e0a99d82ff862e9387a2d525ea175a3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5308a0ebfc8c9597b4fa6c67d2331f417f98e701e2f508cb87e9c0264eac1599"
    sha256 cellar: :any,                 arm64_linux:       "861e18e59ad5632661b34ff3a42f944676eaa9348f6dcb8d7e154e77eb09ead1"
    sha256 cellar: :any,                 x86_64_linux:      "d99b2ed70252474ded1a9878168c30e743a6b34d6df07738c0067079cbd30484"
  end

  depends_on "cmake" => :build # For the vendored BoringSSL library
  depends_on "rust" => :build

  uses_from_macos "llvm" => :build # For libclang, used by the boring-sys crate

  # `test do` binds a local port
  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/meow-app")
    system "cargo", "install", *std_cargo_args(path: "crates/meow-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/meow --version")
    assert_match version.to_s, shell_output("#{bin}/meow-cli --version")

    (testpath/"config.yaml").write <<~YAML
      mixed-port: #{free_port}
      mode: rule
      rules:
        - MATCH,DIRECT
    YAML
    system bin/"meow", "-f", testpath/"config.yaml", "-t"
  end
end
