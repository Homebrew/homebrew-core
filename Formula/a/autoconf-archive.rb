class AutoconfArchive < Formula
  desc "Collection of over 500 reusable autoconf macros"
  homepage "https://savannah.gnu.org/projects/autoconf-archive/"
  url "https://ftpmirror.gnu.org/autoconf-archive/autoconf-archive-2026.12.26.tar.xz"
  mirror "https://ftp.gnu.org/gnu/autoconf-archive/autoconf-archive-2026.12.26.tar.xz"
  sha256 "82195c897bde411400d15addbf7c6df8c39237e3ae324b336f1beaf3b47349a9"
  license "GPL-3.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "644c9498d3ff6fa81f8d363e93c54ba1369eca6004feaf2407503b965b8f832c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0c55c0e1433521a2ba70595f9003989181b3463cf6feb54bf2a5ebfd93ae4b58"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0c55c0e1433521a2ba70595f9003989181b3463cf6feb54bf2a5ebfd93ae4b58"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0c55c0e1433521a2ba70595f9003989181b3463cf6feb54bf2a5ebfd93ae4b58"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6a87acf3411a984becf99dda21a17ba2174439c03a271bd8111a72b30ecd9ae2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "6a87acf3411a984becf99dda21a17ba2174439c03a271bd8111a72b30ecd9ae2"
  end

  depends_on "texinfo" => :build
  # autoconf-archive is useless without autoconf
  depends_on "autoconf"

  deny_network_access!

  def install
    # Build `:all` bottle
    contain_homebrew_prefix = %w[ChangeLog m4/ax_boost_base.m4 doc/autoconf-archive.info]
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
