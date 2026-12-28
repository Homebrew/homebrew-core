class Proteinortho < Formula
  desc "Detecting orthologous genes within different species"
  homepage "https://gitlab.com/paulklemm_PHD/proteinortho"
  url "https://gitlab.com/paulklemm_PHD/proteinortho/-/archive/v6.3.10/proteinortho-v6.3.10.tar.gz"
  sha256 "1b51bc10ea6e98c0e25c95041630aafd44fd965c536cc437732488d6edd4a254"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "94088044db3d75a5ccae21155180a2e0a352f0de8f47f00e9edd52449a02866b"
    sha256 cellar: :any, arm64_golden_gate: "fffa2fcd7d5636b03cad64684fd80854ece2b2a14c8ac126284a8af31d576be1"
    sha256 cellar: :any, arm64_tahoe:       "dbddb7d47c3d20d78e5bac6c4e6c9e580f7981048a8c94a06855b0fbdd574ac5"
    sha256 cellar: :any, arm64_sequoia:     "abd7f02b9b569c192b9c848a9e3c4c389f8e88e1980d03bd3ca2e3fd9bfb5b28"
    sha256 cellar: :any, arm64_linux:       "97ac9991a1d80d840c67087df875bd67276e90340b1a34d25a1917adbb887c2c"
    sha256 cellar: :any, x86_64_linux:      "72920f7066093bc440263a9b85b5614e63188cb7d65f5986ca28594415362d3e"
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
