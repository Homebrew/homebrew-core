class Meow < Formula
  desc "High-performance, rule-based tunneling proxy kernel"
  homepage "https://meow-rs.github.io/meow-rs/"
  url "https://github.com/meow-rs/meow-rs/archive/refs/tags/v0.34.1.tar.gz"
  sha256 "cfd9e67671ae54da1c89af481ad52d02cc9cf934e01278ea611cc699755d4e9d"
  license "MIT"
  head "https://github.com/meow-rs/meow-rs.git", branch: "main"

  bottle do
    manifest_sha256 "23e47e5c8c81e9ffd3f7b9cc2026d254b3fd7f9bf50a97422c4761a16f4165bc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2ba301558dba6a8a71aa09cc88bc1107dff9d572c209411b7908914295eb254d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0c7617f52dd660e979c000bedd4bfa7be0385817d3cacb8f85320f584a27aed9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3db6b1788642f5103f48361e05829264369ad87484a97c050f1ccb353e0ac077"
    sha256 cellar: :any,                 arm64_linux:       "66e99c5ff2690916fb661bc0641389dedfb7cdfec131e12a85c8f33092293ee7"
    sha256 cellar: :any,                 x86_64_linux:      "b5c65abe7d920b413d49b46e1ae1de0b3f57c7af69e3bf6db116e0dd2dacc521"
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
