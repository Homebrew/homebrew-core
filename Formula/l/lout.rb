class Lout < Formula
  desc "Text formatting like TeX, but simpler"
  homepage "https://savannah.nongnu.org/projects/lout"
  url "https://github.com/william8000/lout/archive/refs/tags/3.43.7.tar.gz"
  sha256 "280e53c510aa5db78c8efa375b9a9e216a7ed1ff07f538b38929d43a3c599c70"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "cc02af9ee81339039abda5b10bf8eb243b065252a737654d834da039e4bc3731"
    sha256 arm64_golden_gate: "6b58954ce12946a40f3dc6d3c5eb6dff74afee43634208e2c27a1745f6f76ce6"
    sha256 arm64_tahoe:       "2a6ce478b8140ab7cd3c458eb4db9f605ef9832db0b573efc760efb67a8af133"
    sha256 arm64_sequoia:     "d88f7b9fc211f589558f9a316abc71f0e12fe58887bc0b04a736d2d6487c51f1"
    sha256 arm64_linux:       "80f4df2cabf311f44afb0193fa6f0b8e07bca4c114a069b3a3015551b9911d55"
    sha256 x86_64_linux:      "e419560d7847aa3e6046734ce8e334b20d3ea70652e12f2e4e24b8147959c619"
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
