class Hcxtools < Formula
  desc "Utils for conversion of cap/pcap/pcapng WiFi dump files"
  homepage "https://github.com/ZerBea/hcxtools"
  url "https://github.com/ZerBea/hcxtools/archive/refs/tags/8.1.0.tar.gz"
  sha256 "485ec335cbf51ff418590a94033aae7b8e8d10c73ff9c61243602a27bfd9f9f0"
  license "MIT"
  head "https://github.com/ZerBea/hcxtools.git", branch: "master"

  bottle do
    manifest_sha256 "69aaad33fa13dc71d21642a37abff2af1192de4f31ca10b1274f343daa2c8c97"
    sha256 cellar: :any, arm64_linux:  "2961da3a9a108cdc9289af339a16c6f3b66e4fe521c943b0fb4c11a55021be2e"
    sha256 cellar: :any, x86_64_linux: "f5341ec756543df027c59f82950e4f2666a586795c0d64ac25dc05b956f4cd84"
  end

  depends_on "pkgconf" => :build
  depends_on "curl"
  depends_on :linux
  depends_on "openssl@4"
  depends_on "zlib-ng-compat"

  deny_network_access!

  def install
    bin.mkpath
    man1.mkpath
    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    # Create file with 22000 hash line
    testhash = testpath/"test.22000"
    (testpath/"test.22000").write <<~EOS
      WPA*01*4d4fe7aac3a2cecab195321ceb99a7d0*fc690c158264*f4747f87f9f4*686173686361742d6573736964***
    EOS

    # Convert hash to .cap file
    testcap = testpath/"test.cap"
    system bin/"hcxhash2cap", "--pmkid-eapol=#{testhash}", "-c", testpath/"test.cap"

    # Convert .cap file back to hash file
    newhash = testpath/"new.22000"
    system bin/"hcxpcapngtool", "-o", newhash, testcap

    expected = "WPA*01*4d4fe7aac3a2cecab195321ceb99a7d0*fc690c158264*f4747f87f9f4*686173686361742d6573736964***01"
    assert_equal expected, newhash.read.chomp
  end
end
