class OpenclIcdLoader < Formula
  desc "OpenCL Installable Client Driver (ICD) Loader"
  homepage "https://www.khronos.org/registry/OpenCL/"
  url "https://github.com/KhronosGroup/OpenCL-ICD-Loader/archive/refs/tags/v2026.12.21.tar.gz"
  sha256 "0fa722b38637df38b38bb7298bdc3b23c24c78adcf7d0db2112f77d1675c84c1"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/KhronosGroup/OpenCL-ICD-Loader.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "8923682c755070ddc5b640928d665edf01bf81ad577120be295d51a9a932b923"
    sha256 arm64_golden_gate: "4838778caafc72093db55a1db6277745081b51b82f1dd8f1c5999e659cfaeec8"
    sha256 arm64_tahoe:       "5f324dda6a14f98e16f9e14e7f2034ce04ae539e8eb8cdcafd661e22587a6f24"
    sha256 arm64_sequoia:     "8958167bd5f9733b8150c4f89532b1be72b51e47da51a787406cc87094447d41"
    sha256 arm64_linux:       "a08f30232ba53a9461931a29a4ac5bc5314fb4cbeb10b7dcadd468392048b393"
    sha256 x86_64_linux:      "c407c01175393f77e460261a1e5c4d8b2878d380a23051a6c574853a4c1fd6c9"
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
