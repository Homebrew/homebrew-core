class Cadubi < Formula
  desc "Creative ASCII drawing utility"
  homepage "https://github.com/statico/cadubi/"
  url "https://github.com/statico/cadubi/archive/refs/tags/v1.3.4.tar.gz"
  sha256 "624f85bb16d8b0bc392d761d1121828d09cfc79b3ded5b1220e9b4262924a1a0"
  license "MIT"

  bottle do
    manifest_sha256 "4b5115b8919e185ed73a85bcffd8e83b7b9406e348583ffb83cd971e9032a3a9"
    sha256 cellar: :any_skip_relocation, all: "9c2832e6449cf5fd7ebbadd2427732b242633ba5ad041046e94e80da63e963e6"
  end

  uses_from_macos "perl"

  resource "Term::ReadKey" do
    on_linux do
      url "https://cpan.metacpan.org/authors/id/J/JS/JSTOWE/TermReadKey-2.38.tar.gz"
      sha256 "5a645878dc570ac33661581fbb090ff24ebce17d43ea53fd22e105a856a47290"
    end
  end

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
