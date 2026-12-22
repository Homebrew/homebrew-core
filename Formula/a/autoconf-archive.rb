class AutoconfArchive < Formula
  desc "Collection of over 500 reusable autoconf macros"
  homepage "https://savannah.gnu.org/projects/autoconf-archive/"
  url "https://ftpmirror.gnu.org/autoconf-archive/autoconf-archive-2026.11.11.tar.xz"
  mirror "https://ftp.gnu.org/gnu/autoconf-archive/autoconf-archive-2026.11.11.tar.xz"
  sha256 "2c18f15e2b3bb79e09622b27391df07d8608ce9f07fbfc7c1143fa683891ab26"
  license "GPL-3.0-or-later"
  compatibility_version 1

  bottle do
    rebuild 1
    manifest_sha256 "773af64d6ea987c081035b4fce55731c1476f310120bf31006b14167534f8f38"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "870f7eb52d74b231bc3c3c38a75e95c7792ad87f0789a8ce6bad4c63da8f820e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "870f7eb52d74b231bc3c3c38a75e95c7792ad87f0789a8ce6bad4c63da8f820e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "870f7eb52d74b231bc3c3c38a75e95c7792ad87f0789a8ce6bad4c63da8f820e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "aad258bb58495a4aa028a5eb2928d3eaab5969e7e1e77ffcafe682ffe09d9ccd"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "aad258bb58495a4aa028a5eb2928d3eaab5969e7e1e77ffcafe682ffe09d9ccd"
  end

  depends_on "texinfo" => :build
  # autoconf-archive is useless without autoconf
  depends_on "autoconf"

  deny_network_access!

  def install
    # Build `:all` bottle
    contain_homebrew_prefix = %w[ChangeLog doc/ax_boost_base.texi doc/autoconf-archive.info-1 m4/ax_boost_base.m4]
    inreplace contain_homebrew_prefix, "/opt/homebrew", HOMEBREW_PREFIX

    system "./configure", *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"configure.ac").write <<~M4
      AC_INIT([test], [0.1])
      AX_CHECK_ENABLE_DEBUG
      AC_OUTPUT
    M4

    system formula_opt_bin("autoconf")/"autoconf", "configure.ac"
    assert_path_exists testpath/"autom4te.cache"
  end
end
