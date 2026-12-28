class Entx < Formula
  desc "Analyze randomness and compressibility of byte streams"
  homepage "https://github.com/secworks/entx"
  url "https://github.com/secworks/entx/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "9890e9f26c5b25d94ce18ed908850dfb452367530bf58b3572524fb539c2c343"
  license "CC-BY-SA-4.0"

  on_linux do
    depends_on "bzip2"
    depends_on "zlib"
  end

  def install
    system "make", "entx", "CC=#{ENV.cc}"
    bin.install "build/entx"
    doc.install "LICENSE.md"
  end

  test do
    (testpath/"sample.bin").write("abcdef" * 64)
    assert_match "Entropy", shell_output("#{bin}/entx sample.bin")
  end
end
