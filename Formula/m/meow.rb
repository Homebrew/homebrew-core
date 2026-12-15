class Meow < Formula
  desc "High-performance, rule-based tunneling proxy kernel"
  homepage "https://meow-rs.github.io/meow-rs/"
  url "https://github.com/meow-rs/meow-rs/archive/refs/tags/v0.31.3.tar.gz"
  sha256 "313933e836445f22776abe667e7f6edc81ed28f66dcc2e324c3e0185288b8560"
  license "MIT"
  head "https://github.com/meow-rs/meow-rs.git", branch: "main"

  bottle do
    manifest_sha256 "c29e88c3cb2532498b826ddb67f3b2c822185a278bd36a5887fa1e34cd76aee3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f6ae111b5ec6f6ef26f6afc469efacdcf74be8e6a8b64cbdf085620e14ab132a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0ccbe4164da0a0162b62ef2cdc4c26a2d29bb5914412f9877f3a6e263e5f3b0b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "13510f7c97fb3fe32322e3c56d2d8efffb9ee37411024cdb07150be6fe3d40ae"
    sha256 cellar: :any,                 arm64_linux:       "5b6d806639f3fc237beeb6110d8948e2d34fa03532bf27ae8cd31e5a491b8053"
    sha256 cellar: :any,                 x86_64_linux:      "232228a0d109568e496aab29ac7a1902e025392dbf2b18ea2cb7b4ea7fa99834"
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
