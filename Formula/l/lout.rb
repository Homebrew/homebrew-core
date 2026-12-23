class Lout < Formula
  desc "Text formatting like TeX, but simpler"
  homepage "https://savannah.nongnu.org/projects/lout"
  url "https://github.com/william8000/lout/archive/refs/tags/3.43.8.tar.gz"
  sha256 "38d4105b531a5e3d6c1de62b516e9a54a87357ab58333afc4938c68e233d98f2"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "6ad85da66cd6decb38f79bde7a9964a585286f19a666c086454cd366227ddbde"
    sha256 arm64_golden_gate: "6b3e7713d72d74e83b6a3fc19efd7f418849ca232c1f6e82a4c6ed1ad672511a"
    sha256 arm64_tahoe:       "2fa4b4379b7be61e1c0744b7e50e9ac10462241bfd5fdaa608147b3e235836ee"
    sha256 arm64_sequoia:     "a92201e312310e1946c1b890fd108d12431647acff2c66252bedb41969038f71"
    sha256 arm64_linux:       "4486ab7b7f42fb8b506aa4f028ca1ca26516d5eab5c211eae4944cfdd42acda2"
    sha256 x86_64_linux:      "f63427a7125daa73417da0404d2bf5c01a1fcf641fae5cff21530df9a4fcd3fe"
  end

  deny_network_access!

  def install
    bin.mkpath
    man1.mkpath
    (doc/"lout").mkpath
    system "make", "PREFIX=#{prefix}", "LOUTLIBDIR=#{lib}", "LOUTDOCDIR=#{doc}", "MANDIR=#{man}", "allinstall"
  end

  test do
    input = "test.lout"
    (testpath/input).write <<~EOS
      @SysInclude { doc }
      @Doc @Text @Begin
      @Display @Heading { Blindtext }
      The quick brown fox jumps over the lazy dog.
      @End @Text
    EOS
    assert_match(/^\s+Blindtext\s+The quick brown fox.*\n+$/, shell_output("#{bin}/lout -p #{input}"))
  end
end
