class Regenie < Formula
  desc "Whole genome regression modelling of large genome-wide association studies"
  homepage "https://rgcgithub.github.io/regenie/"
  url "https://github.com/rgcgithub/regenie/archive/refs/tags/v4.1.3.1.tar.gz"
  sha256 "8dacc5b854f73544de0f53219397be92ae85cc5649dd80b1573df9357c3b8bf5"
  license "MIT"
  revision 1
  head "https://github.com/rgcgithub/regenie.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "401390c34dc41c6a03c6637791ac7eb825bebdb1d5e47a8fee595c4283b2b945"
    sha256 cellar: :any, arm64_golden_gate: "43638a61c1df16d880a65f6327debb75d018b6e8b0ae0572bb5ea926093d2f9c"
    sha256 cellar: :any, arm64_tahoe:       "ad7a8c03485810912412586e53fe428d06f971c04e09d2466bd85749bafbf0a0"
    sha256 cellar: :any, arm64_sequoia:     "f262a57d76c8c8695951e32864c53c74d4caccdd92ebb598bad99dcec6305371"
    sha256 cellar: :any, arm64_linux:       "8cdeb953f39f8c62e2821d9f3dd08f5d8de92e00b72577ea0c26f2a52fa5c42d"
    sha256 cellar: :any, x86_64_linux:      "6d5c029b2b3e1b61643d61db7c7972dd02fe31a3ecf43e0a4f5be7e80b2aa5e6"
  end

  depends_on "cmake" => :build
  depends_on "boost"
  depends_on "gcc" # for libgfortran

  uses_from_macos "python" => :build

  # Git mirror as the Fossil server (code.enkre.net) often answers HTTP 508
  resource "bgen" do
    url "https://github.com/nebfield/bgen-git-mirror/archive/refs/tags/v1.1.7.tar.gz"
    sha256 "69703c3f5d6d8c22bd933d2550caf4496f9c8b9876299b162e0b9a2ab2cfa605"

    livecheck do
      url "https://raw.githubusercontent.com/rgcgithub/regenie/refs/tags/v#{LATEST_VERSION}/Dockerfile"
      regex(%r{bgen/tarball/release/v?(\d+(?:\.\d+)+)}i)
    end
  end

  deny_network_access!

  def install
    bgen = buildpath/"bgen"
    resource("bgen").stage bgen
    # Pin C++11 as BGEN's waf build sets no `-std`: https://enkre.net/cgi-bin/code/bgen/tktview/e6c4a71b37
    inreplace bgen/"wscript", "cfg.env.CXXFLAGS = [ '-Wall'", "cfg.env.CXXFLAGS = [ '-std=c++11', '-Wall'"

    cd bgen do
      system "python3", "./waf", "configure"
      system "python3", "./waf"
    end

    ENV["BGEN_PATH"] = bgen
    ENV["HAS_BOOST_IOSTREAM"] = "1"

    gfortran_lib = formula_opt_lib("gcc")/"gcc/current"
    system "cmake", "-S", ".", "-B", "build", "-DCMAKE_LIBRARY_PATH=#{gfortran_lib}", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    pkgshare.install "example"
  end

  test do
    cp pkgshare.glob("example/example.{bed,bim,fam}"), testpath
    cp pkgshare.glob("example/{covariates,phenotype_bin}.txt"), testpath

    system bin/"regenie", "--step", "1", "--bed", "example", "--covarFile", "covariates.txt",
                          "--phenoFile", "phenotype_bin.txt", "--bt", "--bsize", "100",
                          "--lowmem", "--lowmem-prefix", testpath/"tmp", "--out", "fit"

    assert_match "fit_1.loco", (testpath/"fit_pred.list").read
    assert_path_exists testpath/"fit_1.loco"

    system bin/"regenie", "--step", "2", "--bed", "example", "--covarFile", "covariates.txt",
                          "--phenoFile", "phenotype_bin.txt", "--bt", "--bsize", "200",
                          "--firth", "--approx", "--pred", "fit_pred.list", "--out", "assoc"

    results = (testpath/"assoc_Y1.regenie").read
    assert_match "CHROM GENPOS ID ALLELE0 ALLELE1", results
    assert_operator results.lines.count, :>, 10
  end
end
