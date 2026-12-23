class Meow < Formula
  desc "High-performance, rule-based tunneling proxy kernel"
  homepage "https://meow-rs.github.io/meow-rs/"
  url "https://github.com/meow-rs/meow-rs/archive/refs/tags/v0.33.2.tar.gz"
  sha256 "d4cc489070ada29f0a7c174809bcb3b0f7f64b189b383a8a1078928bfc2328d4"
  license "MIT"
  head "https://github.com/meow-rs/meow-rs.git", branch: "main"

  bottle do
    manifest_sha256 "718fef287b12eb266342adec62b4729e5ac829d9c1c5b8ee67cc5723f1ae72f7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "51d3ad5345618b44086362cbbbe63a601b2df890662092d21a077a586d660921"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "faf38ae871827f31756b413ef66a0e42705cab7560e08588bf37946b15122abc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2d9c02512537e61341863d86b90839c35781c58c5c481e88d7bfe74b02c5af7f"
    sha256 cellar: :any,                 arm64_linux:       "c295bf1732708cda200ef78d23d8ed3ca306453f60f8b2e2d760f110a14f96f9"
    sha256 cellar: :any,                 x86_64_linux:      "455f7ef585e85010a9c7b7f1a923588908abd9374869b4bf264a4e2633c85b02"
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
