class Openkermit < Formula
  desc "Scriptable network and serial communication for UNIX and VMS"
  homepage "https://www.openkermit.org/"
  url "https://github.com/openkermit/ckermit/archive/refs/tags/v11.1.524.tar.gz"
  sha256 "77dcfa24227c65210fced11c42697285148507c59402b34580dbbad2db5b9cc1"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "9b3ec8764ef5e1366feb73f297e696358b3f61bdca8f5de00444d795b5406357"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fb2a8db9a0799a014ce7a8e4206e91ff8234a64a53955acd3dfa18cc1f9958c5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9d59230bc870091fb584c25b62fe8bf19271dd7a885bf240791f0cf08b523a99"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "90a227bb3ee1ce8c9de51eee7fcbe8a5219a22dd1285c89505955c0b4900d7ad"
    sha256 cellar: :any,                 arm64_linux:       "da775d0841826f4b548089230285ade02c2c93a4460620d17712d71663cf590a"
    sha256 cellar: :any,                 x86_64_linux:      "4a9e7388e6b8228ffa0cdd604f0cea027433dde2cd5bf5d6f4ece88620dbd4da"
  end

  uses_from_macos "libxcrypt"
  uses_from_macos "ncurses"

  deny_network_access!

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
