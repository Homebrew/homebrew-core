class Krunkit < Formula
  desc "CLI tool to start VMs with libkrun"
  homepage "https://github.com/libkrun/krunkit"
  url "https://github.com/libkrun/krunkit/archive/refs/tags/v1.3.2.tar.gz"
  sha256 "ce714476e62db927cc872e4d2f066f5f756f6f54fef2f0cc4fc82329be75c86d"
  license "Apache-2.0"
  revision 1
  compatibility_version 1

  bottle do
    manifest_sha256 "b6fd3b92cb6d0f845a354d5fc8f7b7cc4ffc225c1000d1642efbfa29de4ab615"
    sha256 cellar: :any, arm64_golden_gate: "c24998ca54126bc6728b22f3cb750dc7067b3b035268f0b4334c3779f2840965"
    sha256 cellar: :any, arm64_tahoe:       "e93b593b755491cc11a32495c638ce9f72c1db53a62dd6e2ee0a19cae4cdf7ae"
    sha256 cellar: :any, arm64_sequoia:     "b699d2df8a997aa20d673789c4346cdad10d212597a935098fc8d3343fed6194"
  end

  depends_on "rust" => :build
  depends_on "libkrun@1" # TODO: migrate to `libkrun`, https://github.com/libkrun/krunkit/issues/128
  depends_on :macos

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "make", "install", "PREFIX=#{prefix}"
    pkgshare.install "edk2/KRUN_EFI.silent.fd"
  end

  test do
    assert_match "krunkit #{version}", shell_output("#{bin}/krunkit --version")
    assert_match "vcpus must be a minimum of 1",
                 shell_output("#{bin}/krunkit --cpus 0 --memory 1024 2>&1", 1)
  end
end
