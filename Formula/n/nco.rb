class Nco < Formula
  desc "Command-line operators for netCDF and HDF files"
  homepage "https://nco.sourceforge.net/"
  url "https://github.com/nco/nco/archive/refs/tags/5.4.3.tar.gz"
  sha256 "0b10cd8aca283765b657442020304fd356002b1170139895ceb672b58a976448"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "c88b7c55224a9a5958b456db17b461631be274818962e28855298f012053da79"
    sha256 cellar: :any, arm64_golden_gate: "ee0b6d3028b957168ece3aa8417ca6d6b73877bef929bbc5667ee263f2a02b98"
    sha256 cellar: :any, arm64_tahoe:       "b5a1568cdc432666ba1a566f70430f8cf02ef940514f3d83b959582968a56172"
    sha256 cellar: :any, arm64_sequoia:     "97901d602ad5bc37ec552643ddbd48a2f089b419282e8a5ed8f9249a705774c1"
    sha256 cellar: :any, arm64_linux:       "8f44d0d70af0baf63b5b076359a59e217bfb4554f63b6162d4b4d9a050f825b8"
    sha256 cellar: :any, x86_64_linux:      "af14f92b86c83edb4c18d26fd37bdcf96339775babf233596463ed5d5e0c0d1c"
  end

  head do
    url "https://github.com/nco/nco.git", branch: "master"
    depends_on "autoconf" => :build
    depends_on "automake" => :build
  end

  depends_on "gettext" => :build
  depends_on "openjdk" => :build # needed for antlr2
  depends_on "gsl"
  depends_on "netcdf"
  depends_on "texinfo"
  depends_on "udunits"

  uses_from_macos "flex" => :build

  on_macos do
    depends_on "gettext"
  end

  resource "antlr2" do
    url "https://github.com/nco/antlr2/archive/refs/tags/antlr2-2.7.7-1.tar.gz"
    sha256 "d06e0ae7a0380c806321045d045ccacac92071f0f843aeef7bdf5841d330a989"
  end

  resource "homebrew-example_nc", :test do
    url "https://archive.unidata.ucar.edu/software/netcdf/examples/WMI_Lear.nc"
    sha256 "e37527146376716ef335d01d68efc8d0142bdebf8d9d7f4e8cbe6f880807bdef"
  end

  deny_network_access!

  def install
    resource("antlr2").stage do
      args = ["--disable-csharp"]
      # Help old config scripts identify arm64 linux
      args << "--build=aarch64-unknown-linux-gnu" if OS.linux? && Hardware::CPU.arm64?

      system "./configure", *args, *std_configure_args(prefix: buildpath)
      system "make"

      (buildpath/"libexec").install "antlr.jar"
      (buildpath/"include").install "lib/cpp/antlr"
      (buildpath/"lib").install "lib/cpp/src/libantlr.a"

      (buildpath/"bin/antlr").write <<~SH
        #!/bin/sh
        exec "#{formula_opt_bin("openjdk")}/java" -classpath "#{buildpath}/libexec/antlr.jar" antlr.Tool "$@"
      SH

      chmod 0755, buildpath/"bin/antlr"
    end

    ENV.append "CPPFLAGS", "-I#{buildpath}/include"
    ENV.append "LDFLAGS", "-L#{buildpath}/lib"
    ENV.prepend_path "PATH", buildpath/"bin"
    system "./autogen.sh" if build.head?
    system "./configure", "--disable-dependency-tracking",
                          "--prefix=#{prefix}",
                          "--enable-netcdf4"
    system "make", "install"
  end

  test do
    testpath.install resource("homebrew-example_nc")
    output = shell_output("#{bin}/ncks --json -M WMI_Lear.nc")
    assert_match '"time": 180', output
  end
end
