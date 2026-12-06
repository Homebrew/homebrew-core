class Openkermit < Formula
  desc "Scriptable network and serial communication for UNIX and VMS"
  homepage "https://www.openkermit.org/"
  url "https://github.com/openkermit/ckermit/archive/refs/tags/v11.1.521.tar.gz"
  sha256 "4a8f5c48b058f0dcb12f8307057c33a04830974132f2ded6bb4c43a17ce3fdbf"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "143d45b4be2e2c23a9d5e24233be998a8e1b877835074cc18d959c1bb9493764"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7818faf2b0093e0159b83084bfee4e2d1f2d1a8a711dee90bd70c5d8e7e49a61"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "429dde90a6d2859b81e45d1fc4c62d7f8130b3f612a05c6b27d4540cfb7f329e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7e654a7e124a7d87e1fa40879d1c1283fabb08bc040d54fa5ce43b93359536be"
    sha256 cellar: :any,                 arm64_linux:       "4b57c9281e590ed4ff7e09fc2160a4df30f856bccdc64da41722f4415fb65d48"
    sha256 cellar: :any,                 x86_64_linux:      "ed161bc0e008dee29411ea6cdfdb73b494c207855b3217d9a834ea7e111c579b"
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
