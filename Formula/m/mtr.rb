class Mtr < Formula
  desc "'traceroute' and 'ping' in a single tool"
  homepage "https://www.bitwizard.nl/mtr/"
  url "https://github.com/traviscross/mtr/archive/refs/tags/v0.97.tar.gz"
  sha256 "ac613e53c982300f3c6c1111be0e07e27271a7fec8a15d37f1c32a7a8c365d75"
  # Main license is GPL-2.0-only but some compatibility code is under other licenses:
  # 1. portability/queue.h is BSD-3-Clause
  # 2. portability/error.* is LGPL-2.0-only (only used on macOS)
  # 3. portability/getopt.* is omitted as unused
  license all_of: ["GPL-2.0-only", "BSD-3-Clause", "LGPL-2.0-only"]
  compatibility_version 1
  head "https://github.com/traviscross/mtr.git", branch: "master"

  bottle do
    manifest_sha256 "c4cf670ec4e864175c2f48d8e0feefd9134eca530226f045781560e74f2928f2"
    sha256 cellar: :any, arm64_golden_gate: "b202a1495e80ffb8173b73459802ef3024cb3a3cd7dba979769b861b85cdcb80"
    sha256 cellar: :any, arm64_tahoe:       "21f0f520a555578eb22bbf4a969caed320c195ef6e9abb99d4975af45633090b"
    sha256 cellar: :any, arm64_sequoia:     "c23fc8780b9870a2ab8f64400f2c1413c7b16ec7f07ed2f0cb9d933fd52c78e0"
    sha256 cellar: :any, arm64_linux:       "0c41b06405f12379995526cae23aee20ac7474b5ff58e78c80a46115ca69ae13"
    sha256 cellar: :any, x86_64_linux:      "70391e9bf486af3c6dc426ddeffed585787173e13a8674ceb8a4146b18590c89"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "pkgconf" => :build
  depends_on "jansson"

  allow_network_access! :test

  def install
    # Fix UNKNOWN version reported by `mtr --version`.
    inreplace "configure.ac",
              "m4_esyscmd([build-aux/git-version-gen .tarball-version])",
              version.to_s

    args = %W[
      --disable-silent-rules
      --without-glib
      --without-gtk
      --with-bashcompletiondir=#{bash_completion}
    ]
    system "./bootstrap.sh"
    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  def caveats
    <<~EOS
      mtr requires root privileges so you will need to run `sudo mtr`.
      You should be certain that you trust any software you grant root privileges.
    EOS
  end

  test do
    # We patch generation of the version, so let's check that we did that properly.
    assert_match "mtr #{version}", shell_output("#{sbin}/mtr --version")
    if OS.mac?
      # mtr will not run without root privileges
      assert_match "Failure to open", shell_output("#{sbin}/mtr google.com 2>&1", 1)
      assert_match "Failure to open", shell_output("#{sbin}/mtr --json google.com 2>&1", 1)
    else
      # mtr runs but won't produce useful output without extra privileges
      assert_match "2.|-- ???", shell_output("#{sbin}/mtr google.com 2>&1")
      assert_match '"dst": "google.com"', shell_output("#{sbin}/mtr --json google.com 2>&1")
    end
  end
end
