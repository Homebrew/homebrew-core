class Dcd < Formula
  desc "Auto-complete program for the D programming language"
  homepage "https://github.com/dlang-community/DCD"
  url "https://github.com/dlang-community/DCD.git",
      tag:      "v0.19.6",
      revision: "48d671d79b718389373a7d456f66b93a2c129e9b"
  license "GPL-3.0-or-later"
  head "https://github.com/dlang-community/dcd.git", branch: "master"

  bottle do
    manifest_sha256 "f261940a446c5f83e3d8d579208b54753371ff7b645f8175ea91c3df4433e3a6"
    sha256               arm64_golden_gate: "7c2ece30c18a3fa901cfb84f089a7c32e36131227a5c08c17a003dbba6d805de"
    sha256               arm64_tahoe:       "637a93580297a6ffa23794a648e415e457cdbb7d8874b1cfe57a97db591ff7dd"
    sha256               arm64_sequoia:     "2fd48f18cf2021b3608703e7f66aebaf43dd0c2a4e5724d03a9ca19af5dc3031"
    sha256 cellar: :any, arm64_linux:       "65c882190e14eaa7b9e3029ef69503cbf3f41a333cc5a5f0dee938d187052232"
    sha256 cellar: :any, x86_64_linux:      "76b61f521e4178b0ac679f1335a1add85cfd73b57c478585710ec5fd1903d457"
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
