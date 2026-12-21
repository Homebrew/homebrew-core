class Hcxtools < Formula
  desc "Utils for conversion of cap/pcap/pcapng WiFi dump files"
  homepage "https://github.com/ZerBea/hcxtools"
  url "https://github.com/ZerBea/hcxtools/archive/refs/tags/8.1.1.tar.gz"
  sha256 "f43547b7b68b585060b7f9103f45cbd2607e94708d16e49e19c025cf93d6966f"
  license "MIT"
  head "https://github.com/ZerBea/hcxtools.git", branch: "master"

  bottle do
    manifest_sha256 "8b3878c2a4b0999a58d12325df30748d13e613296549a91a17bfa87f6999bc07"
    sha256 cellar: :any, arm64_linux:  "f7ae1d87ef165975202a6b256f81dba14e9a35bd6ee1b534f6c13bc3bb272f10"
    sha256 cellar: :any, x86_64_linux: "51278821b9e7974904e0100b4a0072a63cebf0f76c13ac4ad26ecdca2ef5e79b"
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
