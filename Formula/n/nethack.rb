# Nethack the way God intended it to be played: from a terminal.

class Nethack < Formula
  desc "Single-player roguelike video game"
  homepage "https://www.nethack.org/"
  url "https://nethack.org/download/5.0.1/nethack-501-src.tgz"
  version "5.0.1"
  sha256 "4cf201bd1871ae3124d15ebe7d4189af03a0909a13a524f42e383e6fb610745e"
  license "NGPL"
  head "https://github.com/NetHack/NetHack.git", branch: "NetHack-5.0"

  # The /download/ page loads the following page in an iframe and this contains
  # links to version directories which contain the archive files.
  livecheck do
    url "https://www.nethack.org/common/dnldindex.html"
    regex(%r{href=.*?/v?(\d+(?:\.\d+)+)/?["' >]}i)
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    manifest_sha256 "654a09e8d83701ce7d7a105e036594fab8d0c4d724d8e8bb32a6dcfc4805c73f"
    sha256 arm64_golden_gate: "2c19a559ceca567eb20c4fe976e37f70d97f54cc02ec1ec3418c22543cf9c932"
    sha256 arm64_tahoe:       "4ed420ea146cea8d1db4e8db8b21471a5058ece3e714696f754765365264f115"
    sha256 arm64_sequoia:     "6c778031601539eaa003d5350ef383311832157e313c75b2f95ce2e726e924cf"
    sha256 arm64_sonoma:      "62417badde3fbbd385613140aefd6f72271cf24397cdc2f713cfcc1d96cfb8b1"
    sha256 sonoma:            "e66b26d59fdb22fe8c8b5516cfb56771ebbcd4893e37c99326b3a073c8c06b9d"
    sha256 arm64_linux:       "7eed963a9502ddabe4314e4c06afdc60453b5e7d4d9172605946081ea888a15c"
    sha256 x86_64_linux:      "a7e677736166fa625a926028c41097d40535b6dd8ac19dd6ad27aabf027ee623"
  end

  depends_on "groff" => :build
  depends_on "ncurses"

  deny_network_access!

  def install
    cd "sys/unix" do
      os = OS.mac? ? "macOS" : "linux"
      hintfile = if build.head?
        Dir["hints/#{os}.*"].first
      else
        "hints/#{os}.#{version.major.to_i}#{version.minor.to_i}#{version.patch.to_i}"
      end

      # Enable wizard mode for all users
      inreplace "sysconf", /^WIZARDS=.*/, "WIZARDS=*"

      # Enable curses interface
      # Setting VAR_PLAYGROUND preserves saves across upgrades
      inreplace "hints/include/dirs-perms#{File.extname(hintfile)}" do |s|
        s.change_make_var! "HACKDIR", libexec
        s.change_make_var! "CHOWN", "true"
        s.change_make_var! "CHGRP", "true"
      end
      inreplace hintfile do |s|
        s.gsub! "#-POST", "CFLAGS+=-DVAR_PLAYGROUND='\"#{HOMEBREW_PREFIX}/share/nethack\"'\n#-POST"
      end

      system "sh", "setup.sh", hintfile
    end

    # Build everything in-order; no multi builds.
    ENV.deparallelize
    # Fixes https://github.com/NetHack/NetHack/issues/274
    # see https://github.com/Homebrew/brew/issues/14763.
    ENV.O0

    system "make", "install", "WANT_WIN_CURSES=1", "WANT_WIN_TTY=1"
    bin.install_symlink libexec/"nethack"
    man6.install "doc/nethack.6"
  end

  post_install_steps do
    mkdir_p "{{HOMEBREW_PREFIX}}/share/nethack/save"
    touch "{{HOMEBREW_PREFIX}}/share/nethack/xlogfile"
    touch "{{HOMEBREW_PREFIX}}/share/nethack/logfile"
    touch "{{HOMEBREW_PREFIX}}/share/nethack/perm"
    touch "{{HOMEBREW_PREFIX}}/share/nethack/record"
    touch "{{HOMEBREW_PREFIX}}/share/nethack/save/.keepme"
    set_permissions ["{{HOMEBREW_PREFIX}}/share/nethack", "{{HOMEBREW_PREFIX}}/share/nethack/save"], "g+w",
                    recursive: false
  end

  test do
    system bin/"nethack", "-s"
    assert_match (HOMEBREW_PREFIX/"share/nethack").to_s,
                 shell_output("#{bin}/nethack --showpaths")
  end
end
