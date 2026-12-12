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
    manifest_sha256 "8f7f02fff1089613c9e48994e2cf543deeafa10c9f843780f6c243ccc0a02737"
    sha256 cellar: :any, arm64_golden_gate: "d97901ecf10487fd92f7f34a193e1e0698499ca040003f9841ce676d42bc5f7a"
    sha256 cellar: :any, arm64_tahoe:       "7f02efbd0f4bc7f93ffe34d0c640b59fc0cf942de0831832e39a880f6fe11e11"
    sha256 cellar: :any, arm64_sequoia:     "3b43f3393502055f80869b1f9a4da0dfd12ea09e26dcfc334e03ed3eddf79ab0"
    sha256 cellar: :any, arm64_linux:       "84f4dc9f9b0703b535b08fbd277702e0ae7528521bfb0f749df49bcaff0c844a"
    sha256 cellar: :any, x86_64_linux:      "1d081f85065dc8535c8e9fb85ee16b99a2cc6f04be83d4ad4aaaa3daa9906fc7"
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
