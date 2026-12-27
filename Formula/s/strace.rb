class Strace < Formula
  desc "Diagnostic, instructional, and debugging tool for the Linux kernel"
  homepage "https://strace.io/"
  url "https://github.com/strace/strace/releases/download/v7.4/strace-7.4.tar.xz"
  sha256 "0f25f761009ddf1da342570ee30ebcda48306a30a88c3689aa99f7ee8f4ec2b4"
  license "LGPL-2.1-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "0428d2f523db1319fc4207886223607096bb010bce664b010021398b0700be89"
    sha256 cellar: :any, arm64_linux:  "c97a11e6ae2f2b8d958ab412261b44c8d9d6dd256c09c4f5c815bba54ab1f48f"
    sha256 cellar: :any, x86_64_linux: "47f9eeefe8bcee6bc9162a66f9c5b734129f37e0299dec87a3d8bac8193c451a"
  end

  head do
    url "https://github.com/strace/strace.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
  end

  depends_on :linux

  deny_network_access!

  def install
    system "./bootstrap" if build.head?
    system "./configure", "--disable-silent-rules",
                          "--enable-mpers=no", # FIX: configure: error: Cannot enable m32 personality support
                          *std_configure_args.reject { |s| s["--disable-debug"] }
    system "make", "install"
  end

  test do
    out = `"strace" "true" 2>&1` # strace the true command, redirect stderr to output
    assert_match "execve(", out
    assert_match "+++ exited with 0 +++", out
  end
end
