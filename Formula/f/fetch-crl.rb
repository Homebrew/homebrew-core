class FetchCrl < Formula
  desc "Retrieve certificate revocation lists (CRLs)"
  homepage "https://wiki.nikhef.nl/grid/FetchCRL3"
  url "https://dist.eugridpma.info/distribution/util/fetch-crl3/fetch-crl-3.0.25.tar.gz"
  sha256 "e466f90a7f8deb9bbe29874897a308f456f8775dd0e00b4971757f97d5855151"
  license "Apache-2.0"

  livecheck do
    url "https://dist.eugridpma.info/distribution/util/fetch-crl/"
    regex(/href=.*?fetch-crl[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "4679edcb7d84ca8e87c5f415b1060f8027ec40e4542eb59a8641102492372388"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2385527f2d6cb73580e951ac76bcdfa89cfe526695db164b39304e1b58a97146"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2385527f2d6cb73580e951ac76bcdfa89cfe526695db164b39304e1b58a97146"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2385527f2d6cb73580e951ac76bcdfa89cfe526695db164b39304e1b58a97146"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1b211afaed479ca3f780bb8409c684f4364b56155a8bac56abf3ba3d9052499e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "9752e315cb9d6eaec70792ea3363c219fb548ac324aaea849b05e211e5c98779"
  end

  uses_from_macos "perl"

  on_linux do
    resource "LWP" do
      url "https://cpan.metacpan.org/authors/id/O/OA/OALDERS/libwww-perl-6.43.tar.gz"
      sha256 "e9849d7ee6fd0e89cc999e63d7612c951afd6aeea6bc721b767870d9df4ac40d"
    end

    resource "HTTP::Request" do
      url "https://cpan.metacpan.org/authors/id/O/OA/OALDERS/HTTP-Message-6.18.tar.gz"
      sha256 "d060d170d388b694c58c14f4d13ed908a2807f0e581146cef45726641d809112"
    end

    resource "URI" do
      url "https://cpan.metacpan.org/authors/id/O/OA/OALDERS/URI-1.76.tar.gz"
      sha256 "b2c98e1d50d6f572483ee538a6f4ccc8d9185f91f0073fd8af7390898254413e"
    end

    resource "HTTP::Date" do
      url "https://cpan.metacpan.org/authors/id/O/OA/OALDERS/HTTP-Date-6.05.tar.gz"
      sha256 "365d6294dfbd37ebc51def8b65b81eb79b3934ecbc95a2ec2d4d827efe6a922b"
    end

    resource "Try::Tiny" do
      url "https://cpan.metacpan.org/authors/id/E/ET/ETHER/Try-Tiny-0.28.tar.gz"
      sha256 "f1d166be8aa19942c4504c9111dade7aacb981bc5b3a2a5c5f6019646db8c146"
    end
  end

  deny_network_access!

  def install
    if OS.linux?
      ENV.prepend_create_path "PERL5LIB", libexec/"lib/perl5"
      resources.each do |r|
        r.stage do
          system "perl", "Makefile.PL", "INSTALL_BASE=#{libexec}"
          system "make"
          system "make", "install"
        end
      end
    end

    system "make", "install", "PREFIX=#{prefix}", "ETC=#{etc}", "CACHE=#{var}/cache"

    if OS.linux?
      bin.env_script_all_files libexec/"bin", PERL5LIB: ENV["PERL5LIB"]
    end
  end

  test do
    system bin/"fetch-crl", "-l", testpath
  end
end
