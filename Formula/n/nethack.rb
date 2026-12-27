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
    manifest_sha256 "9579addbbce59164d9d4cb7ee727a6e59f3dabaf36495db4f6c4783db3fd8e4a"
    sha256 arm64_golden_gate: "6557b70071f8961c3a777f9cd40712f845ccfe3558a932a26364880d2d919930"
    sha256 arm64_tahoe:       "e974eb5fa5985431387e4eda219f8f4dc7905472fc29e33e1ec81c0e89684d88"
    sha256 arm64_sequoia:     "9396dd1c239f4712857b7e43bfe8a89a98311979d55c605abe1fe9ce33cdb879"
    sha256 arm64_linux:       "d1b5e8cfef25ae4892652c4dc3a495a0a58d3802f155de2f22de753433972b29"
    sha256 x86_64_linux:      "83e7110053619eea55f3a08531c4aea5e346ad1ca41b6a95aca309a3ad3d9e11"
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
