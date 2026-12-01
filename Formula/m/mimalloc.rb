class Mimalloc < Formula
  desc "Compact general purpose allocator"
  homepage "https://github.com/microsoft/mimalloc"
  url "https://github.com/microsoft/mimalloc/archive/refs/tags/v3.7.2.tar.gz"
  sha256 "17dc88504eeb6afd06608fb3ee9ded73e1b482a8a606fbccf195a0fd3200b7eb"
  license "MIT"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "fd959ab3a26cf46829d2078fddacc75796640255c5c35e2895c31854c2abaa0e"
    sha256 cellar: :any, arm64_golden_gate: "c06417f33667b010903b28993791cf033c93c3e04990a7ff6bb4ed8d0c06e673"
    sha256 cellar: :any, arm64_tahoe:       "43ee7f52cb820e10ebb5f343f7a9c1aeb303d69666aae2dc9fe7bc3af207e015"
    sha256 cellar: :any, arm64_sequoia:     "74ca6e1191501bd34319769865bc67962ca393799f5d5f56037f216c72c310ee"
    sha256 cellar: :any, arm64_linux:       "12dd664ea5e25f7c408036d54728c9029335dee7900b9847f8067f1e4a0e8f14"
    sha256 cellar: :any, x86_64_linux:      "dd9df99a714cf5b980c5e9bb5c5c59a67eaa500ff7074783d653ec5573a903bc"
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
