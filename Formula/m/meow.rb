class Meow < Formula
  desc "High-performance, rule-based tunneling proxy kernel"
  homepage "https://meow-rs.github.io/meow-rs/"
  url "https://github.com/meow-rs/meow-rs/archive/refs/tags/v0.33.0.tar.gz"
  sha256 "ec7dc7012245a6968a99cdb183da75aa9e95c15c951f4b235347a250bfa89aef"
  license "MIT"
  head "https://github.com/meow-rs/meow-rs.git", branch: "main"

  bottle do
    manifest_sha256 "2635ac7f414b3b1283447132a951046ebd0431726ee2622e096ffad2b5b12c64"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d5b35def48c44796385aff50f7f394a12a72dbcd0ec2b062e1e5d2cf7fff202a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7dcf90665cd73f215f44eac4cfda1ed07d8ff895b00a9cd8f7103e248fdf3834"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3ad628978335646723e844ba907f47107ce99ed997bf287719d0e7a1626a6854"
    sha256 cellar: :any,                 arm64_linux:       "04e81601d76784303aad75f0e6d7f53ddf008cfeb18044a45549335a8deafb36"
    sha256 cellar: :any,                 x86_64_linux:      "10d0aab9c41a505233ada1139f926b723e4e9559ea883d28a3181dd1c92bdfca"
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
