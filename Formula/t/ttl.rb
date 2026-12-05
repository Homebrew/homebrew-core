class Ttl < Formula
  desc "Modern traceroute/mtr-style TUI with hop stats and ASN/geo enrichment"
  homepage "https://github.com/lance0/ttl"
  url "https://github.com/lance0/ttl/archive/refs/tags/v0.27.1.tar.gz"
  sha256 "d40b3982332a72cf2101b24e97020bef276c91c4bdafad65f2d212e31df4a2d5"
  license "MIT"

  head "https://github.com/lance0/ttl.git", branch: "master"

  bottle do
    manifest_sha256 "d2b26305baa37667996cf95e348ac9f8d165b52009198413c318774574a4b211"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3036a5169168067ee36db97d7878c7a19c2c887847d521a2c83c92a162600494"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "42cd354b1c24fc647f619c3ac392c2bbb5fe2fd41cfb3ebe6aa3c0ff014aa5be"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "895bcf27e1ed7c0119791ced9b8d2cb1acd5dcdf11970ea8fcb4e8a57d79f63c"
    sha256 cellar: :any,                 arm64_linux:       "9446d51cf6bc38c7a068741e2b512db19b2717c904052a4eba245698caa1d7ef"
    sha256 cellar: :any,                 x86_64_linux:      "aac91d876bae575bb37d5181a0ff4a7015b25e16d213a06c14cf4faa02cce7e5"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"ttl", shell_parameter_format: "--completions=")
  end

  test do
    assert_match "ttl", shell_output("#{bin}/ttl --help")
    assert_match "Insufficient permissions", shell_output("#{bin}/ttl 127.0.0.1 2>&1", 1)
  end
end
