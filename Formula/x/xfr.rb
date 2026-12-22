class Xfr < Formula
  desc "Modern network bandwidth testing with TUI"
  homepage "https://github.com/lance0/xfr"
  url "https://github.com/lance0/xfr/archive/refs/tags/v0.15.1.tar.gz"
  sha256 "7e7829ddcc08d5c023b805b5f5d1fcdf710b9092c5a97683b6e339d62ef0bfb2"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/lance0/xfr.git", branch: "master"

  bottle do
    manifest_sha256 "600841877bb1ef51288a6c7d0a99655827cf64c5686c1dd721f9f277c4394a40"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "93cfa69f6861be19832a87371e6e2e0a6b1bd4fc030a8ac901fa85a12b27ce08"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d9898d34a2d7f6a1c008177ab807e047d03ee374acc2df4e0c62b38c3038b95c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a1a8d1c528000312a0016f4309cba66006248d7ff18de0cca9b557fa70aada9b"
    sha256 cellar: :any,                 arm64_linux:       "5f1e716b3fc567522cef519b4623be0e6c9f754f14da3e1c72b4f86bdb9802bc"
    sha256 cellar: :any,                 x86_64_linux:      "e103b006d6821c0fec519f8d41c154fcd76f1a45c84678045396e97622724fcb"
  end

  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"xfr", shell_parameter_format: "--completions=")
    man1.install "docs/xfr.1"
  end

  test do
    ENV["XFR_NO_UPDATE_CHECK"] = "1"
    port = free_port
    with_test_process(bin/"xfr", "serve", "--port", port.to_s, "--no-mdns") do
      sleep 1
      output = shell_output("#{bin}/xfr 127.0.0.1 --port #{port} --time 1sec --json")
      assert_operator JSON.parse(output)["bytes_total"], :>, 0
    end
  end
end
