class Procps < Formula
  desc "Utilities for browsing procfs"
  homepage "https://gitlab.com/procps-ng/procps"
  url "https://gitlab.com/procps-ng/procps/-/archive/v4.0.8/procps-v4.0.8.tar.gz"
  sha256 "b6deed79d141033e745409e4dca20bb520952272e0bd758d8315e9245f7443e4"
  license "GPL-2.0-or-later"
  compatibility_version 1
  head "https://gitlab.com/procps-ng/procps.git", branch: "master"

  bottle do
    manifest_sha256 "92a6eb050e893dc9456e74aa33264ce51a93e3adb3f6b5bf5c79603c8f41679f"
    sha256 arm64_linux:  "a168acd0224c76cdc89022836f48194e007d6ffa6b5e883858c716518a4b45db"
    sha256 x86_64_linux: "e4422bdda0cf4e375f9c7d1a5c02b127ea54542554c63a463595a3113f42e278"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "gettext" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build
  depends_on :linux
  depends_on "ncurses"

  def install
    system "./autogen.sh"
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"

    # kill and uptime are also provided by coreutils
    rm [bin/"kill", bin/"uptime", man1/"kill.1", man1/"uptime.1"]
  end

  test do
    system bin/"ps", "--version"
    assert_match "grep homebrew", shell_output("#{bin}/ps aux | grep homebrew")
  end
end
