class Uhdm < Formula
  include Language::Python::Virtualenv

  desc "Universal Hardware Data Model, modeling of the SystemVerilog Object Model"
  homepage "https://github.com/chipsalliance/UHDM"
  url "https://github.com/chipsalliance/UHDM/archive/refs/tags/v2.0.tar.gz"
  sha256 "2636d2ba8c21d093994625e5f07a50184843c8d1fd0b1b59735cb14745c2206d"
  license "Apache-2.0"
  revision 1
  compatibility_version 1
  head "https://github.com/chipsalliance/UHDM.git", branch: "master"

  bottle do
    manifest_sha256 "43a317069bf32b70e28f114bbfd985464865a1290e12412dae08f3bf3d40c9b2"
    sha256 cellar: :any, arm64_golden_gate: "f8f7f9f80e08c1f0cca71aa756783a719b6b0ec3119431ed4c1a7526d89f3005"
    sha256 cellar: :any, arm64_tahoe:       "67a5070e9ea3ec6cfce3d79befa4ea9c629b3193ba13f66b12068c92cbdb569e"
    sha256 cellar: :any, arm64_sequoia:     "d0d3505efb418a7b8ff5ae2e86518cde185c1b2e6e53adac84d15dac62f5cb4a"
    sha256 cellar: :any, arm64_linux:       "3ce5a895d0c87b4b4c01521f3c92fb2e639ef4d9999cff358bcf28b9e656de5c"
    sha256 cellar: :any, x86_64_linux:      "92ba5fbf1c93903735f99d32c82074dedb01978a1a0065a944118f50b873eeaa"
  end

  depends_on "cmake" => :build
  depends_on "python-setuptools" => :build
  depends_on "python@3.15" => :build
  depends_on "pkgconf" => :test
  depends_on "capnp"

  pypi_packages package_name:   "",
                extra_packages: "orderedmultidict"

  resource "orderedmultidict" do
    url "https://files.pythonhosted.org/packages/5c/62/61ad51f6c19d495970230a7747147ce7ed3c3a63c2af4ebfdb1f6d738703/orderedmultidict-1.0.2.tar.gz"
    sha256 "16a7ae8432e02cc987d2d6d5af2df5938258f87c870675c73ee77a0920e6f4a6"
  end

  resource "six" do
    url "https://files.pythonhosted.org/packages/94/e7/b2c673351809dca68a0e064b6af791aa332cf192da575fd474ed7d6f16a2/six-1.17.0.tar.gz"
    sha256 "ff70335d468e7eb6ec65b95b99d3a2836546063f63acc5171de367e834932a81"
  end

  deny_network_access!

  def install
    venv = virtualenv_create(buildpath/"venv", python3)
    venv.pip_install resources, build_isolation: false

    args = %W[
      -DBUILD_SHARED_LIBS=ON
      -DUHDM_BUILD_TESTS=OFF
      -DUHDM_USE_HOST_GTEST=ON
      -DUHDM_USE_HOST_CAPNP=ON
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DPython3_EXECUTABLE=#{buildpath}/venv/bin/python
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    # Create a minimal .uhdm file and ensure executables work
    (testpath/"test.cpp").write <<~CPP
      #include <cassert>
      #include <stdlib.h>
      #include "uhdm/constant.h"
      #include "uhdm/uhdm.h"
      #include "uhdm/uhdm_types.h"  // for uhdmconstant
      #include "uhdm/vhpi_user.h"   // vpi_user functions.
      #include "uhdm/vpi_uhdm.h"    // struct uhdm_handle
      int main() {
        UHDM::Serializer serializer;
        UHDM::constant *value = serializer.MakeConstant();
        value->VpiFile("hello.v");
        value->VpiLineNo(42);
        value->VpiSize(12345);
        value->VpiDecompile("decompile");
        uhdm_handle uhdm_handle(UHDM::uhdmconstant, value);
        vpiHandle vpi_handle = (vpiHandle)&uhdm_handle;
        assert(vpi_get_str(vpiFile, vpi_handle) == std::string("hello.v"));
        assert(vpi_get(vpiLineNo, vpi_handle) == 42);
        assert(vpi_get(vpiSize, vpi_handle) == 12345);
        assert(vpi_get_str(vpiDecompile, vpi_handle) == std::string("decompile"));
      }
    CPP

    flags = shell_output("pkg-config --cflags --libs UHDM").chomp.split
    system ENV.cxx, "test.cpp", "-o", "test", "-fPIC", "-std=c++17", *flags
    system testpath/"test"
  end
end
