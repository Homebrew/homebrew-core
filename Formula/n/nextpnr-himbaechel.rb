class NextpnrHimbaechel < Formula
  desc "Portable FPGA place and route tool for Gowin FPGAs"
  homepage "https://github.com/YosysHQ/nextpnr"
  url "https://github.com/YosysHQ/nextpnr/archive/refs/tags/nextpnr-0.11.1.tar.gz"
  sha256 "2af682d94abf3f3e116f2fad36dc7db314fa93bfbb185e63619f2ec4f5fe40dc"
  license "ISC"
  revision 1
  head "https://github.com/YosysHQ/nextpnr.git", branch: "main"

  bottle do
    manifest_sha256 "f4f76a68f5d23ded0ff3070b8b7d0f36b4561bfe1064e6c9e3217a6bf61983d2"
    sha256 cellar: :any, arm64_golden_gate: "a26498193b5d46ede31a7310c29c627b14ff00da027b06bd86769fd80a7276a8"
    sha256 cellar: :any, arm64_tahoe:       "6f58a1098858d7e6590a9ef52695607f22fb0f75019b91dacb4fc806c71ddf5c"
    sha256 cellar: :any, arm64_sequoia:     "23336c19d5b51d1cf678a3b93339fec613eab9d240888d86968e53879467f519"
    sha256 cellar: :any, arm64_linux:       "fdcaae4be860086c612bf4dab45b702da7289ec31d0b2a22128b0ad8dba3fc62"
    sha256 cellar: :any, x86_64_linux:      "9d06320a602e008e8d55e680917478d02d126ff51d1162c3985a7f6024091372"
  end

  depends_on "apicula" => :build
  depends_on "cmake" => :build
  depends_on "eigen" => :build
  depends_on "yosys" => :test
  depends_on "boost"
  depends_on "python@3.15"

  deny_network_access!

  def install
    args = %W[
      -DARCH=himbaechel
      -DHIMBAECHEL_UARCH=gowin
      -DAPYCULA_INSTALL_PREFIX=#{formula_opt_libexec("apicula")}
    ]
    # Reduce overlinking to xz and zstd
    args << "-DCMAKE_EXE_LINKER_FLAGS=-Wl,-dead_strip_dylibs" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"blinky.v").write <<~VERILOG
      module top(input clk, output led);
        assign led = clk;
      endmodule
    VERILOG

    (testpath/"tangnano9k.cst").write <<~CST
      IO_LOC "clk" 52;
      IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
      IO_LOC "led" 10;
      IO_PORT "led" IO_TYPE=LVCMOS18 PULL_MODE=NONE;
    CST

    yosys = formula_opt_bin("yosys")/"yosys"
    system yosys, "-p", "read_verilog blinky.v; synth_gowin -json blinky.json"
    system bin/"nextpnr-himbaechel", "--json", "blinky.json", "--write", "placed.json",
                                     "--device", "GW1NR-LV9QN88PC6/I5",
                                     "--vopt", "family=GW1N-9C",
                                     "--vopt", "cst=tangnano9k.cst"
    assert_path_exists testpath/"placed.json"
  end
end
