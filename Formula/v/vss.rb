class Vss < Formula
  desc "Very Simple Syntax (VSS) programming language"
  homepage "https://github.com/siddharth-1118/vss-language"
  url "https://github.com/siddharth-1118/vss-language/archive/refs/tags/v3.5.0.tar.gz"
  sha256 "c1a5502ce8bed289bf0c8abe290418112cf2058269f4822f53f67a28eb9351d3"
  license "MIT"

  def install
    system "make", "-C", "vss", "CC=#{ENV.cc}", "VERSION=#{version}", "BUILD_TYPE=Release"
    bin.install "vss/vss"
    prefix.install "packages"
  end

  test do
    (testpath/"hello.vss").write('say "hello homebrew"')
    assert_match "hello homebrew", shell_output("#{bin}/vss run hello.vss")
  end
end
