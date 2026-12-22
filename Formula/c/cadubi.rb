class Cadubi < Formula
  desc "Creative ASCII drawing utility"
  homepage "https://github.com/statico/cadubi/"
  url "https://github.com/statico/cadubi/archive/refs/tags/v1.3.4.tar.gz"
  sha256 "624f85bb16d8b0bc392d761d1121828d09cfc79b3ded5b1220e9b4262924a1a0"
  license "MIT"

  bottle do
    rebuild 1
    manifest_sha256 "5325501ba08228ab183f8d6b33cff9a630378d879f46731db5620a409137cd69"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8c9e733f0c86421334e37f5a9abdb0a7daca4baa1eef29eaebfd82700358c5ac"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8c9e733f0c86421334e37f5a9abdb0a7daca4baa1eef29eaebfd82700358c5ac"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8c9e733f0c86421334e37f5a9abdb0a7daca4baa1eef29eaebfd82700358c5ac"
    sha256 cellar: :any,                 arm64_linux:       "ff1e863b0c9d9462fbab5b390780a9923fd9b08d2855be2d3b12815f16902a13"
    sha256 cellar: :any,                 x86_64_linux:      "ab263233e1e036f39b22b9a1e231f2950d6df0a6833aaac3af4d0c62b255b075"
  end

  uses_from_macos "perl"

  resource "Term::ReadKey" do
    on_linux do
      url "https://cpan.metacpan.org/authors/id/J/JS/JSTOWE/TermReadKey-2.38.tar.gz"
      sha256 "5a645878dc570ac33661581fbb090ff24ebce17d43ea53fd22e105a856a47290"
    end
  end

  deny_network_access!

  def install
    inreplace "cadubi", "$Bin/help.txt", "#{doc}/help.txt"
    bin.install "cadubi"
    doc.install "help.txt"
    man1.install "cadubi.1"

    return unless OS.linux?

    ENV.prepend_create_path "PERL5LIB", libexec/"lib/perl5"

    resource("Term::ReadKey").stage do
      system "perl", "Makefile.PL", "INSTALL_BASE=#{libexec}",
                                    "INSTALLMAN1DIR=none",
                                    "INSTALLMAN3DIR=none",
                                    "NO_PACKLIST=1",
                                    "NO_PERLLOCAL=1"
      system "make", "install"
    end

    bin.env_script_all_files(libexec/"bin", PERL5LIB: ENV["PERL5LIB"])
  end

  test do
    require "pty"
    PTY.spawn(bin/"cadubi", "-v") do |r, w, pid|
      assert_match "cadubi (Creative ASCII Drawing Utility By Ian) #{version}", r.gets
    ensure
      r.close
      w.close
      Process.wait(pid)
    end
  end
end
