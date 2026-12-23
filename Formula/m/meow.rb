class Meow < Formula
  desc "High-performance, rule-based tunneling proxy kernel"
  homepage "https://meow-rs.github.io/meow-rs/"
  url "https://github.com/meow-rs/meow-rs/archive/refs/tags/v0.33.3.tar.gz"
  sha256 "e892e72eae083eebae4c672ab58a27f150b4da9fc23315e72fe1e711c960f1ee"
  license "MIT"
  head "https://github.com/meow-rs/meow-rs.git", branch: "main"

  bottle do
    manifest_sha256 "4c8a3a03b9b4d85aeab87eb35404c5a4735cb3e9f8609c701f898fd53f077940"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cdff6966390a72b215dd596ce3491f40c92dbebdeb618bf939f6056c0ba7b557"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "74f700ced201b666471313b8f28d6e82a371209404c5f4291f773031e6fdae87"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "21328c941e1d5075044e2989d6702bb1a91aff0f375f61ec911cda6a31a655b2"
    sha256 cellar: :any,                 arm64_linux:       "3415b667ea5ce7efdd3998b6e729532c7c4cd5a3ecaa739f7d018ed678b07048"
    sha256 cellar: :any,                 x86_64_linux:      "2e8dd178fa7ab410874eb9fec65c5cff9a14edb179cbe7d9941d6c4662787b5e"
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
