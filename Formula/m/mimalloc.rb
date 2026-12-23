class Mimalloc < Formula
  desc "Compact general purpose allocator"
  homepage "https://github.com/microsoft/mimalloc"
  url "https://github.com/microsoft/mimalloc/archive/refs/tags/v3.7.3.tar.gz"
  sha256 "c588f4c202a6e009258125f163b4964a435aa2c9abc0f158de2a7c8d2682e684"
  license "MIT"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "9ee4d290cf46df450878438877e3b7f1a740d74668dedfb1903efa1ee41ee399"
    sha256 cellar: :any, arm64_golden_gate: "46fdf24f80cba5ca3fffadb557bfe70e2665186bccce2894aabc0b652d989ba1"
    sha256 cellar: :any, arm64_tahoe:       "e03e70e095d0868876e3acf86be22f9735d80dd05c08e3f64bdc1c889fd3e9af"
    sha256 cellar: :any, arm64_sequoia:     "a120fafff60727731702a7a0e209cbb14d94530439d3fdc10d48eb75ad2d505a"
    sha256 cellar: :any, arm64_linux:       "4e9b54837e8330191003b576c924db70361d431aec703a0370d791d6ddb25c01"
    sha256 cellar: :any, x86_64_linux:      "154b7453987e72550f8a45cb9f85d36b645a784164591fff2d6ee03c19076890"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DMI_INSTALL_TOPLEVEL=ON", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    pkgshare.install "test"
  end

  test do
    cp pkgshare/"test/main.c", testpath
    system ENV.cc, "main.c", "-L#{lib}", "-lmimalloc", "-o", "test"
    assert_match(/blocks\s+peak\s+total\s+current\s+block\s+total/, shell_output("./test 2>&1"))
  end
end
