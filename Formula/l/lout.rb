class Lout < Formula
  desc "Text formatting like TeX, but simpler"
  homepage "https://savannah.nongnu.org/projects/lout"
  url "https://github.com/william8000/lout/archive/refs/tags/3.43.6.tar.gz"
  sha256 "af3b113d5706167ad49270d62ea497b3bf643757447a8d68a3b0f517aabc5478"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "32c974bcc3cd88f1d30e25c3129fac501dd141771ec38a108f26b06fe88af16f"
    sha256 arm64_golden_gate: "596ebce00fde112509194bd163b44b4687dd16f79256026d7a364b64f269b113"
    sha256 arm64_tahoe:       "46005d3b968adbad2b64375332f61f017c8ce2febc2b378d1da08baeaf4a7251"
    sha256 arm64_sequoia:     "c3c17d794b896c0199b0eefce605e8cc031554f838087103659eab0978e3ba47"
    sha256 arm64_linux:       "ce913e297a8caf430cc09ddbf0d655d76b3094ef87854e02a7f15bff51770d94"
    sha256 x86_64_linux:      "5f84b4c8ab1e5e1d6291068ef2bdbf095e00939f96e6b6df1c1d45f3d5dcd5fb"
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
