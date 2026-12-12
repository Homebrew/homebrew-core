class Mtr < Formula
  desc "'traceroute' and 'ping' in a single tool"
  homepage "https://www.bitwizard.nl/mtr/"
  url "https://github.com/traviscross/mtr/archive/refs/tags/v0.96.tar.gz"
  sha256 "73e6aef3fb6c8b482acb5b5e2b8fa7794045c4f2420276f035ce76c5beae632d"
  # Main license is GPL-2.0-only but some compatibility code is under other licenses:
  # 1. portability/queue.h is BSD-3-Clause
  # 2. portability/error.* is LGPL-2.0-only (only used on macOS)
  # 3. portability/getopt.* is omitted as unused
  license all_of: ["GPL-2.0-only", "BSD-3-Clause", "LGPL-2.0-only"]
  revision 1
  compatibility_version 1
  head "https://github.com/traviscross/mtr.git", branch: "master"

  bottle do
    manifest_sha256 "898efd783d9d040a5c64498fe7f7a1ee798371e1a70aed0d03b634bcf17c7ce0"
    sha256 cellar: :any, arm64_golden_gate: "c015e8e3f7110930bb34a31480ddcabcc4d3b8c0c73a6f3521dc649a6daef0f2"
    sha256 cellar: :any, arm64_tahoe:       "b5882b9f55c26bc1b73782a81057cf73bfb115b3a4fc6b25a160f3d27cc99213"
    sha256 cellar: :any, arm64_sequoia:     "724489937de38cce61cb1e8bcf2126a97124ef23463d6df4b010b595974404a5"
    sha256 cellar: :any, arm64_linux:       "265202723448545358c2dbeefab5b10291fd30a6a3461756b5034f28ca8e9f8a"
    sha256 cellar: :any, x86_64_linux:      "714f0aacbaee7df10e998a289047ade4b5ef57f6c8df797165f9f7a5cd2e76be"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "pkgconf" => :build
  depends_on "jansson"

  patch do
    url "https://github.com/traviscross/mtr/commit/48e1794414d338ce47abc0f27c25ade8788af9c3.patch?full_index=1"
    sha256 "9723f259bcbe2bcb3d80e6d39b2782fcbaaae59d692ac6fafe7316b1678e1209"
    type :backport
    resolves "CVE-2026-14461"
  end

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
