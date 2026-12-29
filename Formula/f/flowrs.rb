class Flowrs < Formula
  desc "TUI application for Apache Airflow"
  homepage "https://github.com/jvanbuel/flowrs"
  url "https://github.com/jvanbuel/flowrs/archive/refs/tags/flowrs-tui-v0.18.11.tar.gz"
  sha256 "f50278d9790106c5430583e10d03ed5b3525292d863594eb9c06754db073f296"
  license "MIT"
  head "https://github.com/jvanbuel/flowrs.git", branch: "main"

  livecheck do
    url :stable
    regex(/^flowrs-tui-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "f6ad18ce54ed5cdffbc0f869e75aa599eb7342f053d72c3508abeaa877b858ff"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7e6573f95300da8bbd074a3ea42b1eefb72ce21e252d98e1d9d5aea5288234e3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "901fe98601393edc6dbe11db79feccc0b32b02da63b3bcea774c93077219f1a9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7ee1d37e4f56753296b82a545749238964a63ac864b164e89593bd9477820d34"
    sha256 cellar: :any,                 arm64_linux:       "c6eab24df5c2d80349bdde792e49237c37c15c37093b8a8ac9fd5954282cd72a"
    sha256 cellar: :any,                 x86_64_linux:      "d9cf39835bd5d0d3977216f1fc5fc9a1c01830d9b35be7c54db3bea79567c5d3"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/flowrs --version")
    assert_match "No servers found in the config file", shell_output("#{bin}/flowrs config list")
  end
end
