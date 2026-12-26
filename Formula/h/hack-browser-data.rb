class HackBrowserData < Formula
  desc "Command-line tool for decrypting and exporting browser data"
  homepage "https://github.com/moonD4rk/HackBrowserData"
  url "https://github.com/moonD4rk/HackBrowserData/archive/refs/tags/v1.3.0.tar.gz"
  sha256 "2ae3b43a63549d3eba98dc9c64095620c1f781a198aaf3f695bdcf9ea2baac92"
  license "MIT"
  head "https://github.com/moonD4rk/HackBrowserData.git", branch: "main"

  bottle do
    manifest_sha256 "981b9bc4f8e36f454070c03d62a13ff2e2c999770a3f5cc0b60c9160684ddb88"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cd9db5deee5643e2adc4bb0ad0054a8729b5c165e0038ad9b6c3cea7d1fe9abf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cd9db5deee5643e2adc4bb0ad0054a8729b5c165e0038ad9b6c3cea7d1fe9abf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cd9db5deee5643e2adc4bb0ad0054a8729b5c165e0038ad9b6c3cea7d1fe9abf"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7ff5528045d2afd97fbd6b06819a6b71539aa1bf16b9ff28c90e0d4304899ded"
    sha256 cellar: :any,                 x86_64_linux:      "e3f45c74fbd9ffc75a2868fba0d6e8d40e7f36dc434f190115d15d5d377661ab"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=#{version}
      -X main.commit=#{tap.user}
      -X main.buildDate=#{time.iso8601}
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd/hack-browser-data"

    generate_completions_from_executable(bin/"hack-browser-data", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hack-browser-data version")

    output = shell_output("#{bin}/hack-browser-data -b chrome -f json --dir #{testpath}/results 2>&1")
    assert_match "[WRN] no browsers found\n", output
  end
end
