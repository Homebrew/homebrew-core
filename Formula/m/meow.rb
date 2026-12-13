class Meow < Formula
  desc "High-performance, rule-based tunneling proxy kernel"
  homepage "https://meow-rs.github.io/meow-rs/"
  url "https://github.com/meow-rs/meow-rs/archive/refs/tags/v0.31.1.tar.gz"
  sha256 "33afeafd84029109e448a80c6b0cb363e0822d9f500fbfc2cebcf2eeeb5a6b9a"
  license "MIT"
  head "https://github.com/meow-rs/meow-rs.git", branch: "main"

  bottle do
    manifest_sha256 "51c401542a6689687a4c37acaf6f6fb217a1821dc45a1f8d64446f356c6555d3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c8061f8d04b0f10cbc6a953263c6f2bd60d19304971ac716315cdd3611465444"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3d9d5d2be2804d06e69ff02707ffaed82cce97a0201ff80d680f8f939fabce3d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c45a6071c7263d3a5ce9a02ec149e8fcedc9437960fbe013cb57054dd6d84e15"
    sha256 cellar: :any,                 arm64_linux:       "1faf42cb0ce46cca54a8d1aad3a7e737ebb69a503677eab1799dda671077e24a"
    sha256 cellar: :any,                 x86_64_linux:      "66b51bd7f41f1c08b0f346324a76ee3e01685defbb30c8791c4e9bd8543efd49"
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
