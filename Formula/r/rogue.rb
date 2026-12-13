class Rogue < Formula
  desc "Dungeon crawling video game"
  # Historical homepage: https://web.archive.org/web/20160604020207/rogue.rogueforge.net/
  homepage "https://sourceforge.net/projects/roguelike/"
  url "https://src.fedoraproject.org/repo/pkgs/rogue/rogue5.4.5a-src.tar.gz/6c1470dab0bdc987d459ae1f0f59e622/rogue5.4.5a-src.tar.gz"
  version "5.4.5a"
  sha256 "6d38e38f95a291e7854162227e7d2de28b51dfbda761707a190c2d7f629cf4a6"
  license "BSD-3-Clause"

  livecheck do
    url "https://src.fedoraproject.org/repo/pkgs/rogue/"
    regex(/href=.*?rogue-?v?(\d+(?:\.\d+)+[a-z]?)(?:-src)?\.t/i)
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    manifest_sha256 "772275aa6ad8621730c77a377a700b3dcafc3cb95b63778a1baa580ad5ad4b56"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1dfb05e4c9d04b7752423cae01fd20a4719e8195a160d55c091cff69903e6f12"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6cb252d3481752b922d79830ffd76f4098b8c13de061fa21bc13d13d5eacf6b3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "84c320392e75c144b1d8452351a5fed9db32e327403cd9e5b9d5e5b3e5e3e161"
    sha256 cellar: :any,                 arm64_linux:       "340432c69109e525323059d37e38d85c7df0eac4b780dfee3ed4dda0b15fd032"
    sha256 cellar: :any,                 x86_64_linux:      "053427ee6555882ad56c4df46bb26fd14395189de007264d7f965b5cd86b1d07"
  end

  uses_from_macos "ncurses"

  deny_network_access!

  def install
    # Fix main.c:241:11: error: incomplete definition of type 'struct _win_st'
    ENV.append "CPPFLAGS", "-DNCURSES_OPAQUE=0 -DNCURSES_INTERNALS"

    args = []
    # Help old config scripts identify arm64 linux
    args << "--build=aarch64-unknown-linux-gnu" if OS.linux? && Hardware::CPU.arm64?

    system "./configure", *args, *std_configure_args

    inreplace "config.h", "rogue.scr", "#{var}/rogue/rogue.scr"

    inreplace "Makefile" do |s|
      # Take out weird man install script and DIY below
      s.gsub! "-if test -d $(man6dir) ; then $(INSTALL) -m 0644 rogue.6 $(DESTDIR)$(man6dir)/$(PROGRAM).6 ; fi", ""
      s.gsub! "-if test ! -d $(man6dir) ; then $(INSTALL) -m 0644 rogue.6 $(DESTDIR)$(mandir)/$(PROGRAM).6 ; fi", ""
    end

    if OS.linux?
      inreplace "mdport.c", "#ifdef NCURSES_VERSION",
        "#ifdef NCURSES_VERSION\nTERMTYPE *tp = (TERMTYPE *) (cur_term);"
      inreplace "mdport.c", "cur_term->type.Strings", "tp->Strings"
    end

    system "make", "install"
    man6.install Utils::Gzip.compress("rogue.6")
    libexec.mkpath
    (var/"rogue").mkpath
  end

  test do
    system bin/"rogue", "-s"
  end
end
