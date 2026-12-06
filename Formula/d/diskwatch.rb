class Diskwatch < Formula
  desc "Cross-platform disk diagnostics TUI"
  homepage "https://www.netwatchlabs.com/labs/diskwatch"
  url "https://github.com/matthart1983/diskwatch/archive/refs/tags/v0.7.3.tar.gz"
  sha256 "a83bfb30ef6552dd72068a4740ee41f97453a91d8ce6c5b6fd2f86a78e0cf472"
  license "MIT"

  bottle do
    manifest_sha256 "daf4f3d4f377acdcbbca1411591a07f71bb1a1591b2121613facbaa9c1487ec0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f8d340837f89c5c4c1258383aa31b3c8d44812c7483f55527fcad1e154488cf5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "886a991c6aaa7f4ffdaca9b4d8e0681c7f401be099010ee979608fef8753e6c1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3ea4bbd09268cadf9e2abafb625034ec10d8d7f5178bfcb5e8c2d685d0b01658"
    sha256 cellar: :any,                 arm64_linux:       "1d5d2b6cdd44f1f72c1cd2f48b3c3cc7e29e5d1a59e4c929ca730b4aa0999f5a"
    sha256 cellar: :any,                 x86_64_linux:      "cb03ef9c07b7d5a60be92eb1662f846281cb8d5fefde630467b114a1f0f0c381"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match "Devices", shell_output("#{bin}/diskwatch --diag")
  end
end
