class Openkermit < Formula
  desc "Scriptable network and serial communication for UNIX and VMS"
  homepage "https://www.openkermit.org/"
  url "https://github.com/openkermit/ckermit/archive/refs/tags/v11.1.522.tar.gz"
  sha256 "0adec2faaefc43fc793466e57da7a4d596499cfcdc46adb4e36a79fc853d881a"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "47fb1d2de7201b897c2ec570cd0ac1e9fa716b8fcd1585fb8be0a14cd7700f2b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5231c67b488b829e36dd6d09037fceea639058cafe0c2599c520cd350bb3cea2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9a564634c9a5e8abc4057ef9f4e56c70db9ef94bd2214498ae3800d364e5086b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "edc6f53624e8159ae3adc6627c3281f4448cc0ccd54adbe5904ee545f846282e"
    sha256 cellar: :any,                 arm64_linux:       "6ee4ca3f557f81b70d420db37bde917ac6b46ed23ff050ebde0ca8a799a4fa53"
    sha256 cellar: :any,                 x86_64_linux:      "932fdf6c7f3bb8dc01a08c2b6c9c3e065c9c7b36863caffff59e905a6e0967d5"
  end

  uses_from_macos "libxcrypt"
  uses_from_macos "ncurses"

  def install
    os = OS.mac? ? "macosx" : "linux"
    system "make", os, "KFLAGS=-DCK_NCURSES -I#{formula_opt_include("ncurses")}"

    man1.mkpath

    # The makefile adds /man to the end of manroot when running install
    # hence we pass share here, not man.  If we don't pass anything it
    # uses {prefix}/man
    system "make", "prefix=#{prefix}", "manroot=#{share}", "install"
  end

  test do
    # /confirm:off keeps this headless.
    system "#{bin}/kermit", "-C",
           "set host /network-type:pseudoterminal \"kermit -x\", get /confirm:off /bin/sh, bye, quit"
    assert_path_exists "sh"
  end
end
