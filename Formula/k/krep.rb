class Krep < Formula
  desc "High-Performance String Search Utility"
  homepage "https://github.com/davidesantangelo/krep"
  url "https://github.com/davidesantangelo/krep/archive/refs/tags/v4.0.0.tar.gz"
  sha256 "475b6e831c3288544e2fc116011c9d951bf97559a41d3caf7eb9d014488d305d"
  license "BSD-2-Clause"

  bottle do
    manifest_sha256 "d7aed33a5621e646e52eedd1ca2c9dc028178298ca0c7b389bd3fe6e2a0e463b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "68c8f71fdc17242bcff590b5098682170e35e73583f5fad7a98384b569ff17c3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "649369f6cf7d613a655f558126e92b1177a991c7c5ffa36184d11279f25ba9f8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "921e17795a2244ee68321df38bae8c05fb750fa3b02356ec89e292142f4b92ae"
    sha256 cellar: :any,                 arm64_linux:       "985cb4442f3264afe2f9179c15c6464d4e6d42a8e12e18613cc5808ac612e1a8"
    sha256 cellar: :any,                 x86_64_linux:      "ccbd41de40c9127eefecfb0e59901668c1fd1b7ece97b9ac85f60a973af11d05"
  end

  deny_network_access!

  def install
    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    assert_match version.major_minor.to_s, shell_output("#{bin}/krep -v")

    text_file = testpath/"file.txt"
    text_file.write "This should result in one match"

    output = shell_output("#{bin}/krep -c 'match' #{text_file}").strip
    assert_match "1", output
  end
end
