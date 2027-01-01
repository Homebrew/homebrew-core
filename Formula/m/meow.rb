class Meow < Formula
  desc "High-performance, rule-based tunneling proxy kernel"
  homepage "https://meow-rs.github.io/meow-rs/"
  url "https://github.com/meow-rs/meow-rs/archive/refs/tags/v0.34.2.tar.gz"
  sha256 "da85c37a98fb5baf05651a38d1574b611817ff317320f3e90c3b35887bf509cd"
  license "MIT"
  head "https://github.com/meow-rs/meow-rs.git", branch: "main"

  bottle do
    manifest_sha256 "4648287a0211b6449c8299d753c0e064c0b9f6e1f7abe8b559d36eeb43bb7f5e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a251732ced6ae8be5f4173bbebfa2bf5e0422dfb072602b9e2bc789f576fe646"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "26c124cde74f3962373640016dadc01ae92dde9987392f6aeb2a8f66bab8846b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "77dd8e554cb44f5d68e60411be5ff9cce8b8c43bb957d59e7a67cb887ccae9c7"
    sha256 cellar: :any,                 arm64_linux:       "b6d08b334791cae403c13f03aadf036af09f41d967e84cd7e2194fc0d7a98aa1"
    sha256 cellar: :any,                 x86_64_linux:      "0f252a0221c3306b833beaef95125a3dbdd9a942b004e2830a22faff72146d46"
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
