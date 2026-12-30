class Rakudo < Formula
  desc "Mature, production-ready implementation of the Raku language"
  homepage "https://rakudo.org"
  url "https://github.com/rakudo/rakudo/archive/refs/tags/2026.12.tar.gz"
  sha256 "5799f2be8bea94cb1318bb3524a646d4b304bfe6a4a5d7902f30ee0709dba5da"
  license "Artistic-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "11db119f8732bd2d94552962cb02b9ddab31d222e4a75a7441ecb68f11a0eead"
    sha256 arm64_golden_gate: "43657563532edde4c722c8f1001626a31746c4863b819b5c76beb676a2d21aed"
    sha256 arm64_tahoe:       "4fc05c11f8d0d741ffd16bde06b95b8665440b9b375ef3af25fe73b31bb26178"
    sha256 arm64_sequoia:     "1d09e5ed9e7188c498474a4a80dc11c4b8098a3138093f4eb8481d90f90dc78b"
    sha256 arm64_linux:       "4a15fd0449cf55bdfb10b883380adfbdd38fed65c6e35d56633b387c9f057c28"
    sha256 x86_64_linux:      "95fd4d23e4e9c82a75758b7423860f3bef64d8c776d6f547db9779ca7066b4aa"
  end

  depends_on "moarvm"
  depends_on "nqp"

  uses_from_macos "perl" => :build

  conflicts_with "rakudo-star"

  resource "nqp-configure" do
    url "https://github.com/Raku/nqp-configure/archive/566ca585735e9dc5abe0f0cf40e1f9912b69c693.tar.gz"
    version "566ca585735e9dc5abe0f0cf40e1f9912b69c693"
    sha256 "8c31ba59d1cec4799c48426934377771609dacd69f169268b40e29776f36c4fd"

    livecheck do
      url "https://api.github.com/repos/rakudo/rakudo/contents/3rdparty/nqp-configure?ref=#{LATEST_VERSION}"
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

    system "perl", "Configure.pl",
                   "--backends=moar",
                   "--prefix=#{prefix}",
                   "--with-nqp=#{formula_opt_bin("nqp")}/nqp"

    # Reduce overlinking on macOS
    if OS.mac?
      inreplace "Makefile" do |s|
        s.change_make_var! "M_LDFLAGS", "#{s.get_make_var("M_LDFLAGS")} -Wl,-dead_strip_dylibs"
      end
    end

    system "make"
    system "make", "install"
    bin.install "tools/install-dist.raku" => "raku-install-dist"
  end

  test do
    out = shell_output("#{bin}/raku -e 'loop (my $i = 0; $i < 10; $i++) { print $i }'")
    assert_equal "0123456789", out
  end
end
