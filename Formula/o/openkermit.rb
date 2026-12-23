class Openkermit < Formula
  desc "Scriptable network and serial communication for UNIX and VMS"
  homepage "https://www.openkermit.org/"
  url "https://github.com/openkermit/ckermit/archive/refs/tags/v11.1.525.tar.gz"
  sha256 "d1606ce7be9fb6da8304840831561c9fcde4123e557f41f3eaabd465ee78668d"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "fae8e09af705ef4042ca2c61d177873b5bda1de277bb6d67a40ad637e508caf1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2d838bd79d92ac482311da4c2b5a969968ee177c087e660d11059df0b0e65531"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ceedaba1e0514ef9854edd32e90e7d406669e6457335a5ac02ae5805205f3f83"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f8bbef05065db9c25b0c421e7e30840de51b71289a7f361ca95addffbe6e9353"
    sha256 cellar: :any,                 arm64_linux:       "ea45589c8c4183557f7af8ad4c8742842d20c2f77f2ffaa9fde1508308891795"
    sha256 cellar: :any,                 x86_64_linux:      "fbfe88b874bc26bb3f97abd18e11f8965cbd697a40d408dc462b2616b43cf8ed"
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
