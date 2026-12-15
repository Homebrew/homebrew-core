class Uhdm < Formula
  include Language::Python::Virtualenv

  desc "Universal Hardware Data Model, modeling of the SystemVerilog Object Model"
  homepage "https://github.com/chipsalliance/UHDM"
  url "https://github.com/chipsalliance/UHDM/archive/refs/tags/v2.2.tar.gz"
  sha256 "82d59f03a2443172a3e2c50b9dc9e23077513a02fe9a6236d5f7f9ed91e54eb1"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/chipsalliance/UHDM.git", branch: "master"

  bottle do
    manifest_sha256 "c8674102374d87e831cf7c5f7328dc1fc5a07d93832ab1ff620b5f68b80c067c"
    sha256 cellar: :any, arm64_golden_gate: "17db2bab35fdb97008607b692e028717e20946f0bc29ec64db182927920bd386"
    sha256 cellar: :any, arm64_tahoe:       "6ba697883335f0b8b6aed1cc559cb17eaf0295cd69bb4e9f18bd7e6f60279e86"
    sha256 cellar: :any, arm64_sequoia:     "6bd672e9167c9ebc0aeb70a0d63f110b3eb26fe1d78f942a780386bf8f2a2537"
    sha256 cellar: :any, arm64_linux:       "44bf0a495d051ecd1f64e767c9b1d248217da646d284fcf1a9e7ffe9b8e8fa68"
    sha256 cellar: :any, x86_64_linux:      "dd002f5bbcf818304899603d4b6870eef6d5c6a8db3f2eadde9b8a95e3daba9e"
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
