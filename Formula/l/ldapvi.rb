class Ldapvi < Formula
  desc "Update LDAP entries with a text editor"
  homepage "http://www.lichteblau.com/ldapvi/"
  url "https://github.com/ldapvi/ldapvi/releases/download/1.9/ldapvi-1.9.tar.gz"
  mirror "http://www.lichteblau.com/download/ldapvi-1.9.tar.gz"
  sha256 "27d805cfbb69ba24fc1d6e3bb38d66da09580cc9d2185d312b793a83646578d4"
  license "GPL-2.0-or-later"
  head "https://github.com/ldapvi/ldapvi.git", branch: "master"

  livecheck do
    url :homepage
    regex(/href=.*?ldapvi[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "4cc480afb6838106ca5645ff8de0b87b7bfcd0fccb02a34fd4774690e91ff1d4"
    sha256 cellar: :any, arm64_golden_gate: "6f503bf387e0cc1a93d049600c1788d283e70f5bf79950ae406481d6dfa87a61"
    sha256 cellar: :any, arm64_tahoe:       "fc5c99b9fb76e57bc14bd679af097025143daf3f5175d2477181b034e85c413a"
    sha256 cellar: :any, arm64_sequoia:     "b7a54ed59bfb079d3540cee0bf57a2de1a071a7c9f0f9e3eaae98ff7e7758a6e"
    sha256 cellar: :any, arm64_linux:       "912d25670ea0885f197531a4abc28ac588c3a88ff59d0f0333d3396e7a30481c"
    sha256 cellar: :any, x86_64_linux:      "1904948940716892b080b2c723abbdb8f5259fc102e835e98b836ad0f86401ee"
  end

  depends_on "pkgconf" => :build

  depends_on "glib"
  depends_on "libxcrypt" # for crypt.h
  depends_on "openssl@4"
  depends_on "popt"
  depends_on "readline"

  uses_from_macos "ncurses"
  uses_from_macos "openldap"

  on_macos do
    depends_on "gettext"
  end

  deny_network_access!

  def install
    # `--disable-debug` sets `-std=c89`, which hides `strdup` on glibc and truncates its pointer
    ENV.append "CPPFLAGS", "-D_GNU_SOURCE" if OS.linux?
    system "./configure", *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"ldapvi", "--version"
  end
end
