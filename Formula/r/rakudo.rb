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
    manifest_sha256 "ff695462ca3fdb369f616a732c59fb9a4707758c31519285e8d8358cb576f569"
    sha256 arm64_golden_gate: "49c3bc609bf21e519d9ad09bd6edcf945d20503566406d0c134aa60c3aedcf5c"
    sha256 arm64_tahoe:       "3081eda44e8a34fba65b85a6546bc47db90c67f8618a6da817af0025db275e00"
    sha256 arm64_sequoia:     "e2990c8f4151b2b527666483dc9c3c157dcde00b4f086800101f187ff766259a"
    sha256 arm64_linux:       "9c8052458e759781ad604d1e271af9370f3cc06e5032322bdfce11ffb7c2fb76"
    sha256 x86_64_linux:      "c734f42c2b5fa41d63ec68b13749cafc476ede76f4843fd4be811bf168fed274"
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
