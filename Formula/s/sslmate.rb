class Sslmate < Formula
  desc "Buy SSL certs from the command-line"
  homepage "https://sslmate.com"
  url "https://packages.sslmate.com/other/sslmate-1.10.1.tar.gz"
  sha256 "934fa2a83ab5d28591f78fda263bcdbb870a2a40abab56bdcd427c61a12ecd65"
  license "MIT"

  livecheck do
    url "https://packages.sslmate.com/other/"
    regex(/href=.*?sslmate[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "60b2db9f92be1fcfd4e3bf7d046821823b08b2aa16093d9b1cc1befbfc7b9d86"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "04d4906956e2bcbbf890167d8144a343f9e68f1814ef2273f2be65a367adfbbe"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "04d4906956e2bcbbf890167d8144a343f9e68f1814ef2273f2be65a367adfbbe"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "04d4906956e2bcbbf890167d8144a343f9e68f1814ef2273f2be65a367adfbbe"
    sha256 cellar: :any,                 arm64_linux:       "bf47ef25d5f0b0b0a5607ab1c5e5969d219abda90542612938baf2fedba88873"
    sha256 cellar: :any,                 x86_64_linux:      "ff9e711338d5c2eb950dbbd0c9fb00216cc1f540b1bf98a99c9a0076b44a5af7"
  end

  uses_from_macos "perl"

  on_linux do
    resource "URI::Escape" do
      url "https://cpan.metacpan.org/authors/id/O/OA/OALDERS/URI-5.34.tar.gz"
      sha256 "de64c779a212ff1821896c5ca2bb69e74767d2674cee411e777deea7a22604a8"
    end

    resource "Term::ReadKey" do
      url "https://cpan.metacpan.org/authors/id/J/JS/JSTOWE/TermReadKey-2.38.tar.gz"
      sha256 "5a645878dc570ac33661581fbb090ff24ebce17d43ea53fd22e105a856a47290"
    end
  end

  deny_network_access!

  def install
    if OS.linux?
      ENV.prepend_create_path "PERL5LIB", libexec/"vendor/lib/perl5"

      resources.each do |r|
        r.stage do
          system "perl", "Makefile.PL", "INSTALL_BASE=#{libexec}/vendor"
          system "make"
          system "make", "install"
        end
      end
    end

    system "make", "PREFIX=#{prefix}"
    system "make", "install", "PREFIX=#{prefix}"
    bin.env_script_all_files(libexec/"bin", PERL5LIB: ENV["PERL5LIB"]) if OS.linux?
  end

  test do
    system bin/"sslmate", "req", "www.example.com"
    # Make sure well-formed files were generated:
    system "openssl", "rsa", "-in", "www.example.com.key", "-noout"
    system "openssl", "req", "-in", "www.example.com.csr", "-noout"
    # The version command tests the HTTP client:
    system bin/"sslmate", "version"
  end
end
