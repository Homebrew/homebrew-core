class Openkermit < Formula
  desc "Scriptable network and serial communication for UNIX and VMS"
  homepage "https://www.openkermit.org/"
  url "https://github.com/openkermit/ckermit/archive/refs/tags/v11.1.523.tar.gz"
  sha256 "9fcc0e763def5b7c22a49599ab0ac00e0cf9e9475e79d7e2992a5fc68217db68"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "6279b1a868631054333e78e924f49df999db8c7f29640d4505f43771f35d603a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f2daa08b5f95f10305d0050acd46afbc8ad6cc72de251014292ff412fca5c847"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6f1bea6bec424ecfd29d2e98d068b191a2f7941ed5da22e317d78fc7708c52f4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e0f5f11ed789ce4625bb0dbd35f27410153d5f947ff51c52d844c916539a3144"
    sha256 cellar: :any,                 arm64_linux:       "6410b5e9efa2b775fb36f516a049f21f816b613427b9841c16beda314ff807b2"
    sha256 cellar: :any,                 x86_64_linux:      "17e6b04f65b4b26bee08dd1b0b1eaed844b93ff75a12b3fb54973e2ceb98597e"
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
