class Mactop < Formula
  desc "Apple Silicon Monitor Top written in Go Lang"
  homepage "https://github.com/metaspartan/mactop"
  url "https://github.com/metaspartan/mactop/archive/refs/tags/v2.1.7.tar.gz"
  sha256 "21cd5484a44b09a38af856fcd28571685c3c94eea239b107f8d4ce47dfeb54ec"
  license "MIT"
  head "https://github.com/metaspartan/mactop.git", branch: "main"

  bottle do
    manifest_sha256 "a00f59c8761a6b10920332fded8202ae3cde61bed077c4e8e4b0b25dd40a8f5b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f00819a5d88b305c6532fe258348510fb74ffb24d900021e50b20a8b3a3d729c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "54ad9501508f9573f40e62c168ae772dd0e42ea42e22446f9d5b0322981b8587"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2359bda6f967270c78831e296fa87cee41ab7220c6c36c443c2ece1385a07b75"
  end

  depends_on "go" => :build
  depends_on arch: :arm64
  depends_on :macos

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  service do
    run [opt_bin/"mactop", "-p", "9101", "--headless"]
    keep_alive true
    log_path var/"log/mactop.log"
    error_log_path var/"log/mactop.error.log"
    process_type :background
    nice 10
  end

  test do
    test_input = "This is a test input for brew"
    assert_match "Test input received: #{test_input}", shell_output("#{bin}/mactop --test '#{test_input}'")
  end
end
