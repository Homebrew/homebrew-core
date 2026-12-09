class Lame < Formula
  desc "High quality MPEG Audio Layer III (MP3) encoder"
  homepage "https://lame.sourceforge.io/"
  url "https://downloads.sourceforge.net/project/lame/lame/4.1/lame-4.1.tar.gz"
  sha256 "9e429838b6f7d222c1c8b13aba22adf51a3dbb5e85ef835a1a9dc3d17967bb11"
  license "LGPL-2.0-or-later"
  compatibility_version 1

  livecheck do
    url :stable
    regex(%r{url=.*?/lame[._-]v?(\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    manifest_sha256 "2144319a724cd076999020ebdd3e0eebfe0f16548ad0732bfb4636977e7064b9"
    sha256 cellar: :any, arm64_golden_gate: "5f4b89ae27a4e39b30226897e015ddeba97a6787785d42d44856cf6478631421"
    sha256 cellar: :any, arm64_tahoe:       "a1d93a3d4659ba1ed1ceba8893fabb148b059da0815e950ca67ffcad03b96f70"
    sha256 cellar: :any, arm64_sequoia:     "e8734fa6582fcb12a485d7dcbdaded755d8b010d3b4b304b7ad5c3c54ad4952e"
    sha256 cellar: :any, arm64_linux:       "1d937a9c115c53464a6b8db5b989355067f14067939b361ee6616d6e2253ff91"
    sha256 cellar: :any, x86_64_linux:      "4c96fb3831293b32be54c5e3fcd8a2c6b0ad36d797aea174880ff571c387c26e"
  end

  depends_on "pkgconf" => :build
  depends_on "mpg123"

  uses_from_macos "ncurses"

  deny_network_access!

  def install
    # LAME still calls undeclared legacy ID3 APIs, which do not compile as C23.
    # https://sourceforge.net/p/lame/bugs/517/
    ENV["ac_cv_prog_cc_c23"] = "no"
    ENV.append_to_cflags "-Wno-implicit-function-declaration"

    system "./configure", "--disable-dependency-tracking",
                          "--disable-debug",
                          "--prefix=#{prefix}",
                          "--enable-nasm"
    system "make", "install"
  end

  test do
    system bin/"lame", "--genre-list", test_fixtures("test.mp3")
  end
end
