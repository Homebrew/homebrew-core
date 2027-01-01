class NextpnrIce40 < Formula
  desc "Portable FPGA place and route tool for Lattice iCE40"
  homepage "https://github.com/YosysHQ/nextpnr"
  license "ISC"
  revision 3
  head "https://github.com/YosysHQ/nextpnr.git", branch: "main"

  stable do
    url "https://github.com/YosysHQ/nextpnr/archive/refs/tags/nextpnr-0.11.1.tar.gz"
    sha256 "2af682d94abf3f3e116f2fad36dc7db314fa93bfbb185e63619f2ec4f5fe40dc"

    # Backport for icestorm 1.2
    patch do
      url "https://github.com/YosysHQ/nextpnr/commit/1e6050d50bb278427f2a99ff73c89c34e8b4bf08.patch?full_index=1"
      sha256 "bae6f821c59975e9ec2e66dda0339ff5e50540ef1e5eaef094907390be341724"
      type :backport
      resolves "https://github.com/YosysHQ/nextpnr/pull/1831"
    end
  end

  bottle do
    manifest_sha256 "52514a6fc10a0e23c5e88a01f81f9f90c373958545dbecba4e57a5f67a3f5c60"
    sha256 cellar: :any, arm64_golden_gate: "04728b56a72faeaac05f64e33a29b6fe04148feee85c66484f82ac375e372be0"
    sha256 cellar: :any, arm64_tahoe:       "cbdfe82d61ce0f6684efa100705d15c47da3c21ab999ce58ec96d8c439423b74"
    sha256 cellar: :any, arm64_sequoia:     "3d753e22ad6051cc5031d268b883f6c974f5215060232b61f344180886af104d"
    sha256 cellar: :any, arm64_linux:       "8c5a27de9ecaf72e6509a77a9597ff4509ec941b43d5a7d2d73846d4bb1d912a"
    sha256 cellar: :any, x86_64_linux:      "b2a24eb38533c9fcdf8b21fb4b84f91ee8c713d0de548002f586ba76880815dd"
  end

  depends_on "cmake" => :build
  depends_on "eigen" => :build
  depends_on "yosys" => :test
  depends_on "boost"
  depends_on "icestorm"
  depends_on "python@3.15"

  deny_network_access!

  def install
    icestorm = Formula["icestorm"]
    args = %W[
      -DARCH=ice40
      -DICESTORM_INSTALL_PREFIX=#{icestorm.prefix}
      -DICEBOX_DATADIR=#{icestorm.pkgshare}/chipdb
    ]
    # Reduce overlinking to xz and zstd
    args << "-DCMAKE_EXE_LINKER_FLAGS=-Wl,-dead_strip_dylibs" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    pkgshare.install "ice40/examples"
  end

  test do
    yosys = formula_opt_bin("yosys")/"yosys"
    icepack = formula_opt_bin("icestorm")/"icepack"
    cp_r (pkgshare/"examples/blinky").children, testpath
    system yosys, "blinky.ys"
    system bin/"nextpnr-ice40", "--hx1k", "--package", "tq144", "--json", "blinky.json",
                                "--pcf", "blinky.pcf", "--asc", "blinky.asc"
    system icepack, "blinky.asc", "blinky.bin"
  end
end
