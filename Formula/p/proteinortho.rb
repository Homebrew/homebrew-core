class Proteinortho < Formula
  desc "Detecting orthologous genes within different species"
  homepage "https://gitlab.com/paulklemm_PHD/proteinortho"
  url "https://gitlab.com/paulklemm_PHD/proteinortho/-/archive/v6.3.10/proteinortho-v6.3.10.tar.gz"
  sha256 "1b51bc10ea6e98c0e25c95041630aafd44fd965c536cc437732488d6edd4a254"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "7c4c2c52222050be90e084642f308bd7643af2313d769076baa9acf34367f924"
    sha256 cellar: :any, arm64_golden_gate: "1c9422560727ae72aca1d88a07589104521fe22153feb93cfb80f71b7b0737a9"
    sha256 cellar: :any, arm64_tahoe:       "a5c378f5ee51910382a686bf00cc02b75be2f51a0d66fe54123ee13195ba2904"
    sha256 cellar: :any, arm64_sequoia:     "aa69237c1f8fe318990bb75f0d7420c5bd0876190e265564af273171b423779c"
    sha256 cellar: :any, arm64_linux:       "3c070cbaa75b3e92912236beb78a05535e2f56170780fee669dbe88a3b287d3f"
    sha256 cellar: :any, x86_64_linux:      "d5f9dd5750aa17dd8354d69d40152f822226eb105adf38a3681d8ee8cd649978"
  end

  depends_on "diamond"
  depends_on "openblas"

  uses_from_macos "perl"

  on_macos do
    depends_on "libomp"
  end

  resource "DBI" do
    url "https://cpan.metacpan.org/authors/id/H/HM/HMBRAND/DBI-1.656.tgz"
    sha256 "ab5f2b9aef00951ed4598723d6131a00b03e68193478dd5e5f211015520a6ef0"
  end

  resource "DBD::SQLite" do
    url "https://cpan.metacpan.org/authors/id/I/IS/ISHIGAKI/DBD-SQLite-1.79.tar.gz"
    sha256 "dce3f4b6959992ed8af971042832e736172a0a4e6101e6b98435dca03a36fc2f"
  end

  deny_network_access!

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
