class Spectra < Formula
  desc "Header-only C++ library for large scale eigenvalue problems"
  homepage "https://spectralib.org"
  url "https://github.com/yixuan/spectra/archive/refs/tags/v1.2.0.tar.gz"
  sha256 "fdfccacba1c77d9b4ffefae7258c760c99e3c8a2823ca87ea5b11a50d297a73b"
  license "MPL-2.0"
  compatibility_version 1
  head "https://github.com/yixuan/spectra.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "aa3c1249e821d060c98c1672f6d37cad85a53d9a78d966b9aae3552be497291e"
    sha256 cellar: :any_skip_relocation, all: "edd1c8fc5c4b6ea0ba64a9b48a0b86f986b0b24c4f6b624b45908b84ea3963f1"
  end

  depends_on "cmake" => :build
  depends_on "eigen"

  deny_network_access!

  def install
    # Workaround to downloading Eigen via CPM
    inreplace "CMakeLists.txt", /Eigen3\n\s*VERSION [\d.]+$/, "Eigen3"

    system "cmake", "-S", ".", "-B", "build", "-DCPM_LOCAL_PACKAGES_ONLY=ON", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    pkgshare.install "examples/DavidsonSymEigs_example.cpp" => "test.cpp"
  end

  test do
    system ENV.cxx, pkgshare/"test.cpp", "-std=c++14",
           "-I#{formula_opt_include("eigen")}/eigen3", "-I#{include}", "-o", "test"

    macos_expected = <<~EOS
      5 Eigenvalues found:
      999.971
       999.04
      997.993
      997.009
      996.023
    EOS

    linux_expected = <<~EOS
      5 Eigenvalues found:
      999.996
      998.952
       997.96
      996.972
      995.967
    EOS

    if OS.mac?
      assert_equal macos_expected, shell_output(testpath/"test")
    else
      assert_equal linux_expected, shell_output(testpath/"test")
    end
  end
end
