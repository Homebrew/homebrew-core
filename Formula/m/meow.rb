class Meow < Formula
  desc "High-performance, rule-based tunneling proxy kernel"
  homepage "https://meow-rs.github.io/meow-rs/"
  url "https://github.com/meow-rs/meow-rs/archive/refs/tags/v0.32.0.tar.gz"
  sha256 "f7ef0621ec0601bb95f8fcc003538126388884211bc2a5f9188f3e72819b608f"
  license "MIT"
  head "https://github.com/meow-rs/meow-rs.git", branch: "main"

  bottle do
    manifest_sha256 "c093a8a87ac5002b50d8dcd969cc03f46b1031375365e13fb4b4831d50af59e1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d0ee2e7606d621ac174bdefa0fe1c437c2da6dd21b2a026d9d66527fa0f24f33"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "05154016df6de6b3d8b574666b89c013f68195711928d07022340b0858561a9f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "179436448e207a19f872cc82b1620be2485f76c773e108d5577f85e828c5769f"
    sha256 cellar: :any,                 arm64_linux:       "557b184adaa251274043dfec1a834b1543af84cb8ab79b1a40a830c805501097"
    sha256 cellar: :any,                 x86_64_linux:      "f8fdb8eeda8b59cd90b983b8e84cfd1b2a3c44c3d9c3e4921169ea48518cae16"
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
