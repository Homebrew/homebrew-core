class Elio < Formula
  desc "Batteries-included terminal file manager with rich previews"
  homepage "https://elio-fm.github.io/"
  url "https://github.com/elio-fm/elio/archive/refs/tags/v1.16.0.tar.gz"
  sha256 "e39da40caf525897fef4e3435c4db6bfca168da57d42ef4628386e14cace35bb"
  license "MIT"

  bottle do
    manifest_sha256 "1cbf175f3c18c5d102725af9150a89eb492a97ce454c09e42edb46def37c0bfb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "64038e62817aa2a732110b248693a66ee469449941b04807f2ce07e3d809f5fd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6468b7f5aea9020dc2d6ab332063f96f1b7d968369ae262bb3c3273f9b65bc56"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2091ec446aaf2f7760a18924bec1115d4abf09118c5d0aa2695912f5904089d2"
    sha256 cellar: :any,                 arm64_linux:       "fc427c59696bca5b0c3428759eed30dfbc144dc5367f86bce6b078e6e4c3ad44"
    sha256 cellar: :any,                 x86_64_linux:      "e51d0aa3fc405c7aa6f323cb58e88dcad78ea8b69f95a21ac88c7b5baf064893"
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
    missing = testpath/"missing-directory"
    output = shell_output("#{bin}/elio #{missing} 2>&1", 1)
    assert_match "no such file or directory", output
  end
end
