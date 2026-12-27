class Ryelang < Formula
  desc "Rye is a homoiconic programming language focused on fluid expressions"
  homepage "https://ryelang.org/"
  url "https://github.com/refaktor/rye/archive/refs/tags/v0.2.87.tar.gz"
  sha256 "fddd98ca722f6ad3eab0198e0526b61c71c194b8624d059bc298ba45e6050aa0"
  license "BSD-3-Clause"
  revision 1
  head "https://github.com/refaktor/rye.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "4a72fff007fbcd1e3b77ef66d7fb1041c44b6d176cc5ebf7c391ec4220a61fa2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7adf872c035f2f71c2e10e63b970d78880fbfc89c91be9cd85cf70ff39d95822"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7adf872c035f2f71c2e10e63b970d78880fbfc89c91be9cd85cf70ff39d95822"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7adf872c035f2f71c2e10e63b970d78880fbfc89c91be9cd85cf70ff39d95822"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "325a7e16d6e5d6096e3689c1ce416e91da2e9eee73f086cd3d872d77cacc987d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "8f9ed116f8261db122a3d2931fb6311047939e2d3e72ef368428d2e9c07a09a2"
  end

  depends_on "go" => :build

  conflicts_with "rye", because: "both install `rye` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"

    ldflags = %W[-X github.com/refaktor/rye/runner.Version=#{version}]

    system "go", "build", *std_go_args(ldflags:, output: bin/"rye")
    bin.install_symlink "rye" => "ryelang" # for backward compatibility
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rye --version")

    (testpath/"hello.rye").write <<~RYE
      "Hello World" .replace "World" "Mars" |print
      "12 8 12 16 8 6" .load .unique .sum |print
    RYE
    assert_path_exists testpath/"hello.rye"
    output = shell_output("#{bin}/rye hello.rye 2>&1")
    assert_match "Hello Mars\n42", output.strip
  end
end
