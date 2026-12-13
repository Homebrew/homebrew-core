class Homeworlds < Formula
  desc "C++ framework for the game of Binary Homeworlds"
  homepage "https://github.com/Quuxplusone/Homeworlds/"
  url "https://github.com/Quuxplusone/Homeworlds/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "3ffbad58943127850047ef144a572f6cc84fd1ec2d29dad1f118db75419bf600"
  license "BSD-2-Clause"
  revision 6
  version_scheme 1

  bottle do
    manifest_sha256 "ba817bce87c9a4fcac15fdccf7c7605bcc456c4a8adc472026012e395f16d4c4"
    sha256 cellar: :any, arm64_golden_gate: "b3b130d4651d1e3b2578777c9111db72fbde1904f1e81e55805b2b3e3b1ed9a9"
    sha256 cellar: :any, arm64_tahoe:       "281b339f6bfd92676b7c7c343df37027ace2610e6754d7e2a7beacb20d7d45bd"
    sha256 cellar: :any, arm64_sequoia:     "f2b3ea5652083517837b4b689bb9cfb4e4349237cd9a30ad615052e299e61a69"
    sha256 cellar: :any, arm64_linux:       "69adff820ec070dd6ff2afaa379378978818215854d4cdbea6a356a92e668cc5"
    sha256 cellar: :any, x86_64_linux:      "06e2b7138b1bebae025d949ce7b47eb5ac1915d4f28132bcd557b0265dc6d4db"
  end

  depends_on "wxwidgets"

  # Fix missing `#include`.
  patch do
    url "https://github.com/Quuxplusone/Homeworlds/commit/bb1a5d2395df4e097122b311c0009801107f4d3a.patch?full_index=1"
    sha256 "a133fb4bdeb4a5d2759a7257989089402e0ad84edbaed86780c26d47e58b8d55"
    type :unofficial
    resolves "https://github.com/Quuxplusone/Homeworlds/pull/6"
  end

  deny_network_access!

  def install
    system "make", "homeworlds-cli", "homeworlds-wx"
    bin.install "homeworlds-cli", "homeworlds-wx"
  end

  test do
    output = shell_output(bin/"homeworlds-cli", 1)
    assert_match "Error: Incorrect command-line arguments", output
  end
end
