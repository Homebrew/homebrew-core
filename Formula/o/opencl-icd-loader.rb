class OpenclIcdLoader < Formula
  desc "OpenCL Installable Client Driver (ICD) Loader"
  homepage "https://www.khronos.org/registry/OpenCL/"
  url "https://github.com/KhronosGroup/OpenCL-ICD-Loader/archive/refs/tags/v2026.12.21.tar.gz"
  sha256 "0fa722b38637df38b38bb7298bdc3b23c24c78adcf7d0db2112f77d1675c84c1"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/KhronosGroup/OpenCL-ICD-Loader.git", branch: "main"

  bottle do
    manifest_sha256 "2073bc352a678bd5687a50137db1f8c39ea2efeea3cb110fd38ca2abe4d73380"
    sha256 cellar: :any, arm64_golden_gate: "73bb22b79f2241a6a51fc7525a12f773b6157e1923836640a68584ae9c945282"
    sha256 cellar: :any, arm64_tahoe:       "6a363a9047e8377bd2ccf20ce652724a68cd843f09440dc584802008f3458edc"
    sha256 cellar: :any, arm64_sequoia:     "9227043e5f807b2edbe51d5c533b917a5ba3d869c6786af19b65be4892e4af43"
    sha256 cellar: :any, arm64_linux:       "67450b46fa912a8bdcba4df44b86e5484b21af9ac4fd61c0d42310d1cc8a184a"
    sha256 cellar: :any, x86_64_linux:      "e8fe6e9e9d7e261676eb4ef13d5cf55d2a538bb6c4fd12a4f408ef7994dd42b4"
  end

  keg_only :shadowed_by_macos, "macOS provides OpenCL.framework"

  depends_on "cmake" => :build
  depends_on "opencl-headers" => [:build, :test]

  conflicts_with "ocl-icd", because: "both install `lib/libOpenCL.so` library"

  deny_network_access!

  def install
    inreplace "loader/icd_platform.h", "\"/etc/", "\"#{etc}/"

    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    pkgshare.install "test/loader_test"
    (pkgshare/"loader_test").install "test/inc/platform", "test/log/icd_test_log.c"
    (etc/"OpenCL/vendors").mkpath # record in binary_relocation_files
  end

  def caveats
    <<~EOS
      The default vendors directory is #{etc}/OpenCL/vendors

      No OpenCL ICD is provided by this formula, so usage will require either
      installing a compatible formula (e.g. `pocl`, `mesa`) or creating an ".icd"
      file in the vendor directory for an externally installed implementation.
    EOS
  end

  test do
    cp_r (pkgshare/"loader_test").children, testpath
    system ENV.cc, *testpath.glob("*.c"), "-o", "icd_loader_test",
                   "-DCL_TARGET_OPENCL_VERSION=310",
                   "-I#{formula_opt_include("opencl-headers")}", "-I#{testpath}",
                   "-L#{lib}", "-lOpenCL"
    assert_match "ERROR: App log and stub log differ.", shell_output("#{testpath}/icd_loader_test", 1)
  end
end
