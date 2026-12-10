class Proteinortho < Formula
  desc "Detecting orthologous genes within different species"
  homepage "https://gitlab.com/paulklemm_PHD/proteinortho"
  url "https://gitlab.com/paulklemm_PHD/proteinortho/-/archive/v6.3.8/proteinortho-v6.3.8.tar.gz"
  sha256 "3e1c8ea935d39e52e58dcacbba2ac61a5f03b61a2544cb6f2851ef7b621ca27e"
  license "GPL-3.0-or-later"

  depends_on "diamond"
  depends_on "openblas"

  uses_from_macos "perl"

  on_macos do
    depends_on "libomp"
  end

  resource "DBI" do
    url "https://cpan.metacpan.org/authors/id/H/HM/HMBRAND/DBI-1.647.tgz"
    sha256 "0df16af8e5b3225a68b7b592ab531004ddb35a9682b50300ce50174ad867d9aa"
  end

  resource "DBD::SQLite" do
    url "https://cpan.metacpan.org/authors/id/I/IS/ISHIGAKI/DBD-SQLite-1.78.tar.gz"
    sha256 "efbad7794bafaa4e7476c07445a33bbfe1040e380baa3395a02635eebe3859d5"
  end

  def install
    ENV.prepend_create_path "PERL5LIB", libexec/"lib/perl5"

    resources.each do |r|
      r.stage do
        system "perl", "Makefile.PL", "INSTALL_BASE=#{libexec}",
                       "INSTALLMAN1DIR=none", "INSTALLMAN3DIR=none"
        system "make"
        system "make", "install"
      end
    end

    ENV.cxx11

    # Enable OpenMP
    if OS.mac?
      ENV.append_to_cflags "-Xpreprocessor -fopenmp -I#{formula_opt_include("libomp")}"
      ENV.append "LDFLAGS", "-L#{formula_opt_lib("libomp")} -lomp"
    end

    bin.mkpath
    system "make", "install", "PREFIX=#{bin}"

    # Make the bundled perl modules (DBI/DBD::SQLite) available at runtime
    libexec_perl5 = libexec/"lib/perl5"
    ([bin/"proteinortho"] + Dir[bin/"*.pl"]).each do |script|
      inreplace script, /\A#!.*$/, "\\0\nuse lib #{libexec_perl5.to_s.dump};"
    end

    doc.install "manual.html"
    pkgshare.install "test"
  end

  test do
    system "perl", "-I#{libexec}/lib/perl5", "-MDBI", "-MDBD::SQLite", "-e", "1"
    system bin/"proteinortho", "-test"
    system bin/"proteinortho_clustering", "-test"

    # This test exercises OpenMP
    cp_r pkgshare/"test", testpath
    files = Dir[testpath/"test/*.faa"]
    system bin/"proteinortho", *files
  end
end
