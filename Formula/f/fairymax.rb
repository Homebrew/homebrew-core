class Fairymax < Formula
  desc "AI for playing Chess variants"
  homepage "https://www.chessvariants.com/index/msdisplay.php?itemid=MSfairy-max"
  url "https://deb.debian.org/debian/pool/main/f/fairymax/fairymax_5.0b.orig.tar.gz"
  sha256 "3e36ba168aa10179225f8dd6953d1c39c4cd4526572765b2e9c77717efe3e52f"
  license :public_domain
  compatibility_version 1

  livecheck do
    skip "No longer developed or maintained"
  end

  bottle do
    rebuild 1
    manifest_sha256 "1c89ccb49e74fafbfaa681c81d627a0ce0106150d04be845908ecc69ee5a83fe"
    sha256 arm64_golden_gate: "00931a50fc21ed7c03fad36ea84cd43d2584e6458296a0dd01206d8440595d5e"
    sha256 arm64_tahoe:       "a10fe6a9cb618abed1eaf1b36c89a0bf95e97d8a6542a7ebfa2be8e4d8bedf50"
    sha256 arm64_sequoia:     "ff66c8d9a55cb7c3567972c8c615ef9a91475322d3ede04f3c0babfcd247910e"
    sha256 arm64_sonoma:      "699b0ba8c10d2452add0b265cc336b835d61e4a2bc0ce00365519d8c3591e52c"
    sha256 arm64_ventura:     "7a431f623e9a7ffc4fe331a5ebe118265a9c0ade9222124516586591e0644286"
    sha256 arm64_monterey:    "eb095e180e6f94ac2fa743df555fc7a8310f17034880868a8bc5605da3b0c681"
    sha256 sonoma:            "3ee1f7a3b2c6f44bdabd314a88e6c7a4b1556a743700d9c35fb593a928e5c3aa"
    sha256 ventura:           "bbf8bfbf45b9a08f721360217552ed277cb612f0878231b6dfc3b50dd84d6b43"
    sha256 monterey:          "ee474cd1bc1cdbfe55d9a4d2495bf43e8ea91675d23f6d86b583198b6ddfc026"
    sha256 arm64_linux:       "261a27e8f75585b61e141c52493a26fcc719ff67bf374550a3fe2e3c085e221b"
    sha256 x86_64_linux:      "7c129786c14d2eb245f90af3300ed059040a8057f5318302f024863516b05b43"
  end

  deny_network_access!

  def install
    # Workaround for newer Clang
    ENV.append_to_cflags "-Wno-implicit-int" if DevelopmentTools.clang_build_version >= 1403

    system "make", "install", "prefix=#{prefix}", "CC=#{ENV.cc}"
  end

  test do
    output = pipe_output(bin/"fairymax", "hint\nquit\n", 0)
    refute_match(/piece-description file .* not found/, output)
  end
end
