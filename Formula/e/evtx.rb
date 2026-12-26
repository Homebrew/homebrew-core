class Evtx < Formula
  desc "Windows XML Event Log parser"
  homepage "https://github.com/omerbenamram/evtx"
  url "https://github.com/omerbenamram/evtx/archive/refs/tags/v0.18.0.tar.gz"
  sha256 "3e1915cc13b36ef043d71b2764fe4ce15ceb809fd20e548e18b63f62e7584023"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/omerbenamram/evtx.git", branch: "master"

  bottle do
    manifest_sha256 "3c9bd840f146e0e149d5155695ac4c080caaefe5d5ab5bf219091489bd6daebf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1163a9ec2832a76dc06e37fbd51deba0310c3a1daada10a998f91579ca099322"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "64353c6feac4ae035b5e61f94b643173e5fcf80d70e31c36da883754acab7952"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4fb79497a959e5fd97fa665306ce33ad51d8b98f0445da2b97eaf19d353a47e2"
    sha256 cellar: :any,                 arm64_linux:       "67319c0015f89462c84c8459c7f2a900189c4153cf24576dd04d6cccebc51de1"
    sha256 cellar: :any,                 x86_64_linux:      "946531508d9ff84aa6a966d688f3748fcf1c9d4acbac27d35d8a7237dfb61d12"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    pkgshare.install "samples"
  end

  test do
    cp pkgshare/"samples/issue_201.evtx", testpath
    assert_match "Remote-ManagementShell-Unknown",
      shell_output("#{bin}/evtx_dump #{pkgshare}/samples/issue_201.evtx")

    assert_match "EVTX Parser #{version}", shell_output("#{bin}/evtx_dump --version")
  end
end
