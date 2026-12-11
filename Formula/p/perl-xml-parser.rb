class PerlXmlParser < Formula
  desc "Perl module for parsing XML documents"
  homepage "https://github.com/cpan-authors/XML-Parser"
  url "https://cpan.metacpan.org/authors/id/T/TO/TODDR/XML-Parser-2.61.tar.gz"
  sha256 "d9ff14ec95b1437c28e98767a5999d294f5e37f07447b72c0932d30ab1e74311"
  license "Artistic-2.0"
  compatibility_version 1
  head "https://github.com/cpan-authors/XML-Parser.git", branch: "main"

  bottle do
    manifest_sha256 "341ddc7119c980f5055e4aa3b487239fdb44fa73dcce1edec5d6ee52502ac677"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5163bd8530b266bb2865050eb772fedf353c1c424e41ef1bb4f3e58154bac696"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4efd16bc7bcc9f26dcb481137de0ea666a8259237dad21f920c9cc242247a82f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2e76480096754be7673d93aeae4d5c1eb9ba94ff9b1bca317ae94a6abb8e3597"
    sha256 cellar: :any,                 arm64_linux:       "895256ec23c3426af538d17bfd01be9983fa5b47c663c498d706c8bb7d0a26e0"
    sha256 cellar: :any,                 x86_64_linux:      "57af28821e8a030dda4b2ef7add9f9b59430a98dcdd317cc34461cd52be3da13"
  end

  depends_on "perl" # macOS Perl already has the XML::Parser module
  uses_from_macos "expat"

  resource "File::ShareDir::Install" do
    url "https://cpan.metacpan.org/authors/id/E/ET/ETHER/File-ShareDir-Install-0.14.tar.gz"
    sha256 "8f9533b198f2d4a9a5288cbc7d224f7679ad05a7a8573745599789428bc5aea0"
  end

  deny_network_access!

  def install
    resource("File::ShareDir::Install").stage buildpath/"File-ShareDir-Install"
    ENV.prepend_path "PERL5LIB", buildpath/"File-ShareDir-Install/lib"

    # Homebrew vendors the new configure-time helper but does not package
    # File::ShareDir at runtime, so keep XML::Parser's legacy @INC fallback.
    inreplace "Expat/Expat.pm",
              "use File::ShareDir ();",
              ""
    inreplace "Expat/Expat.pm",
              "eval { $_share_dir = File::ShareDir::dist_dir('XML-Parser') };",
              "eval {\n    require File::ShareDir;\n    $_share_dir = File::ShareDir::dist_dir('XML-Parser');\n};"

    system "perl", "Makefile.PL", "INSTALLDIRS=vendor", "PREFIX=#{prefix}"
    system "make"
    system "make", "install"
  end

  test do
    system formula_opt_bin("perl")/"perl", "-e", "require XML::Parser;"
  end
end
