class Meow < Formula
  desc "High-performance, rule-based tunneling proxy kernel"
  homepage "https://meow-rs.github.io/meow-rs/"
  url "https://github.com/meow-rs/meow-rs/archive/refs/tags/v0.33.1.tar.gz"
  sha256 "e46ee4d0401ae6c2639b9dd4be93822397f8c35d7ecc6fbcd1ec1ea252e60b72"
  license "MIT"
  head "https://github.com/meow-rs/meow-rs.git", branch: "main"

  bottle do
    manifest_sha256 "52605887e811e0708daadf125147325c1a40d9ab7a485b422b66348dfdd66fe2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3dabf6e36c08dc93e0d6c32bcb64f5ae2ed25c007657395cc7ff704f21073a5a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bde29363c520b0e902ce3dc4cfd2b1d4fa4dbbc9fdad7268ae91a24f8aa3a70e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b98eeef2c33d6774c2481e6ea5ffb78db35e21f8b5254cc0e089ec396012c263"
    sha256 cellar: :any,                 arm64_linux:       "da8d9b8a12e6f41a85a29a7e4fd4122f517c61161929b5aca1ac14218ed4d81d"
    sha256 cellar: :any,                 x86_64_linux:      "9f692438e5e2e1c18dbf14e7ba1311bbc69d580b4d4a1c1858f041bcc9f0c270"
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
