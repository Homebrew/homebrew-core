class Newsraft < Formula
  desc "Terminal feed reader"
  homepage "https://codeberg.org/newsraft/newsraft"
  url "https://codeberg.org/newsraft/newsraft/archive/newsraft-0.39.tar.gz"
  sha256 "6ab5b44cb4cce4fd06b5ab4633a49e3d815a4102895a1f15b68d8e8895dcdf5b"
  license "ISC"

  bottle do
    manifest_sha256 "88b9b3025b69c396aac9920abed5cec7d553fab1e29fa446e6f4b095440f76d9"
    sha256 cellar: :any, arm64_golden_gate: "db4452da4645c9dc1c202cfee25bac4c59116bda4da87069e5bf19c0d3a323c2"
    sha256 cellar: :any, arm64_tahoe:       "3242a2601b74b2ffb7162932daa53549e646d4977e264f8469400200f29a3bec"
    sha256 cellar: :any, arm64_sequoia:     "14a101ec403e6e54e49be865ce0b492eb41b2fa5ded7ba8c5f40d29195380d39"
    sha256 cellar: :any, arm64_linux:       "ec50ab7fe85ea9fd9c5fbfc64f61b84a056bb7b3e17ea838428cffd1a1c9e41e"
    sha256 cellar: :any, x86_64_linux:      "867b18a017e6ceeea149ce56070f812b000259a30c8e7a6669a264dfc2946f49"
  end

  depends_on "gumbo-parser"

  uses_from_macos "curl"
  uses_from_macos "expat"
  uses_from_macos "sqlite"

  deny_network_access!

  def install
    system "make"
    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    ENV["LANG"] = "en_US.UTF-8"
    ENV["LC_ALL"] = "en_US.UTF-8"

    assert_match version.to_s, shell_output("#{bin}/newsraft -v 2>&1")

    system "#{bin}/newsraft -l test 2>&1 || :"
    assert_match "[INFO] Okay... Here we go", File.read("test")

    (testpath/"feeds").write <<~BASH
      $(echo '{"items":[{"date_modified":"2000-01-01T00:00:00"}]}')
    BASH
    system bin/"newsraft", "-f", "feeds", "-d", ":memory:", "-e", "reload-all"
  end
end
