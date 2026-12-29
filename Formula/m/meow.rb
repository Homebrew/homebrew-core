class Meow < Formula
  desc "High-performance, rule-based tunneling proxy kernel"
  homepage "https://meow-rs.github.io/meow-rs/"
  url "https://github.com/meow-rs/meow-rs/archive/refs/tags/v0.34.1.tar.gz"
  sha256 "cfd9e67671ae54da1c89af481ad52d02cc9cf934e01278ea611cc699755d4e9d"
  license "MIT"
  head "https://github.com/meow-rs/meow-rs.git", branch: "main"

  bottle do
    manifest_sha256 "e8f67ab891392f820c81224bb93080f500f98d06fa3a3d61faecad8d801efb4d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "df7552e3744c43e1b7e222d4cdfd33bcc021073422f32cfdb68a1eb436409f07"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a55fd21336336ac148d4eff487079600503c714301d866d46d1784de2daee7c7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b92de852319536970fb35132581a4f9e0ee9cb7dd63ea4acb6d1c5d9b368b311"
    sha256 cellar: :any,                 arm64_linux:       "526ff5308da9ea87d1b47e64e73a9d53c5ec20a62791a6936e25fc3b2e3c0e6d"
    sha256 cellar: :any,                 x86_64_linux:      "9a76d3ae4435910595562a0f64c595473f80b88bda0b9d65b61f3aa93f793bc6"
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
