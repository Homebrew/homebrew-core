class Dcd < Formula
  desc "Auto-complete program for the D programming language"
  homepage "https://github.com/dlang-community/DCD"
  url "https://github.com/dlang-community/DCD.git",
      tag:      "v0.19.5",
      revision: "9eebe552b9cb294585e00e0dc033025e95e8a12e"
  license "GPL-3.0-or-later"
  head "https://github.com/dlang-community/dcd.git", branch: "master"

  bottle do
    manifest_sha256 "70e807a5597c9c558f33543650d4d9049c1b7dc6dcafacb24a21699aadac01e9"
    sha256               arm64_golden_gate: "aa4e5de02b754d4c6702c58d158fe9c8026bc5cbc8a29237cc9a7cb62f5cb06d"
    sha256               arm64_tahoe:       "0c791bf66f7690803e54030f67fce63aa6fef7fa1b2074c0ea90a1b4d45d80d3"
    sha256               arm64_sequoia:     "766f45d0c73f2afe313155c488b1056ef89ca379d123ab95870dd79cd4adad78"
    sha256 cellar: :any, arm64_linux:       "1a3d2e68063be89d348476c32cb7d3bd323ff4ad360404380289f4b863bc7459"
    sha256 cellar: :any, x86_64_linux:      "db917dffa698f15a5aad6d5f59b365519efd8ecee645d29ddb2250997ea3deba"
  end

  depends_on "ldc" => :build

  allow_network_access! :test

  def install
    system "make", "ldc"
    bin.install "bin/dcd-client", "bin/dcd-server"
  end

  test do
    port = free_port

    # spawn a server, using a non-default port to avoid
    # clashes with pre-existing dcd-server instances
    with_test_process(bin/"dcd-server", "-p", port.to_s) do
      # Give it generous time to load
      sleep 0.5
      # query the server from a client
      system bin/"dcd-client", "-q", "-p", port.to_s
    end
  end
end
