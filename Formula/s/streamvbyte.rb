class Streamvbyte < Formula
  desc "Fast integer compression in C"
  homepage "https://fast-pack.github.io/streamvbyte/"
  url "https://github.com/fast-pack/streamvbyte/archive/refs/tags/v3.2.2.tar.gz"
  sha256 "601a945ec20b9c2e420cfcf69868c7201b0c139331e1a9be698e23b5110322d9"
  license "Apache-2.0"
  head "https://github.com/fast-pack/streamvbyte.git", branch: "master"

  bottle do
    manifest_sha256 "d7fda7f451305318bb7b46971407d18e4dc3538f790ddbe467aeb5beaf1c1b43"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "91b056888837dd7f8de57091b7835d0e87c08a520fa5505490d43919580545a2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "94634654a99fbd386d365b13791873f4ca9122124783b142bb65a4c0c2809a22"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d9c02c3b340764636540f0dc68a9cb4adc7526b80d679a79b49272893eeb37e1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fce3c2db3524360bc33bcdf661c25ea9de2a8182c5e850a34b21490e294393e9"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "cf58b7a54bc13bd3cc77e6107c66e3317603d1f2be7c3c969f346a1a2492cba2"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    # Skip downloading CPM which we don't need
    inreplace "CMakeLists.txt", "include(cmake/CPM.cmake)", ""

    system "cmake", "-S", ".", "-B", "build", "-DCMAKE_POLICY_VERSION_MINIMUM=3.5", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    pkgshare.install "examples/example.c"
  end

  test do
    system ENV.cc, pkgshare/"example.c", "-I#{include}", "-L#{lib}", "-lstreamvbyte", "-o", "test"
    system testpath/"test"
  end
end
