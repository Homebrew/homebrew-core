class Nqp < Formula
  desc "Lightweight Raku-like environment for virtual machines"
  homepage "https://github.com/Raku/nqp"
  url "https://github.com/Raku/nqp/archive/refs/tags/2026.12.tar.gz"
  sha256 "8cdcc0260bce9f9dd54a6f9c63860404cb07796206f60baed9a383da156fce76"
  license "Artistic-2.0"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "53b260e2769d30687ea22fe16555a1bc927e9c38e0cebd0e7938246cd94c632b"
    sha256 arm64_golden_gate: "4e225cfa19069d791bd310917271cdf1d38967ea86f3a358ac36c8370d22a614"
    sha256 arm64_tahoe:       "2a92bdb5cf584bc63a03c5c11bcc0484fa782d6aa2fb05c1e3f463ff3218b998"
    sha256 arm64_sequoia:     "7048b658212488b10ec9a3dced52fbfb9919643efaea14cd1f99c2ed5231febf"
    sha256 arm64_linux:       "3b96f9c970d8d7f676a94331eb624ac02257e9d11029d7231dce666dc0ff0bac"
    sha256 x86_64_linux:      "8499f7bd46cf96ec4b850660f2404a0935f9bbcc1aa9cf93101eeb447dbc0135"
  end

  depends_on "moarvm"

  uses_from_macos "perl" => :build

  conflicts_with "rakudo-star", because: "rakudo-star currently ships with nqp included"

  resource "nqp-configure" do
    url "https://github.com/Raku/nqp-configure/archive/d1437267bac250ee59cdb0073cf545628dbedcd1.tar.gz"
    version "d1437267bac250ee59cdb0073cf545628dbedcd1"
    sha256 "a2b1b19cc65dafa37cdcd50124705faaaf36825c8126dba61f1c1920bd4bb992"

    livecheck do
      url "https://api.github.com/repos/Raku/nqp/contents/3rdparty/nqp-configure?ref=#{LATEST_VERSION}"
      strategy :json do |json|
        json["sha"]
      end
    end
  end

  deny_network_access!

  def install
    resources.each do |r|
      (buildpath/"3rdparty"/r.name).install r
    end
    ENV.deparallelize

    # Work around Homebrew's directory structure and help find moarvm libraries
    inreplace "tools/build/gen-version.pl", "$libdir, 'MAST'", "'#{Formula["moarvm"].opt_share}/nqp/lib/MAST'"

    system "perl", "Configure.pl",
                   "--backends=moar",
                   "--prefix=#{prefix}",
                   "--with-moar=#{formula_opt_bin("moarvm")}/moar"
    system "make"
    system "make", "install"
  end

  test do
    out = shell_output("#{bin}/nqp -e 'for (0,1,2,3,4,5,6,7,8,9) { print($_) }'")
    assert_equal "0123456789", out
  end
end
