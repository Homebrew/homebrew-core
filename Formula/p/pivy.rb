class Pivy < Formula
  desc "Python bindings to coin3d"
  homepage "https://github.com/coin3d/pivy"
  url "https://github.com/coin3d/pivy/archive/refs/tags/0.6.12.tar.gz"
  sha256 "1b1d7108cda96dd685c652eeb3c879b51ab0ec0d92ab061955c458e61863be6c"
  license "ISC"
  head "https://github.com/coin3d/pivy.git", branch: "master"

  bottle do
    manifest_sha256 "16470d295d06e4e790b9bb20c90bcfdba72290b7f2635cf7ae396ec9f1651b01"
    sha256 cellar: :any, arm64_golden_gate: "7b2fe26e704b6c939043a422a79c9bf12aff50fe8a4d33d9129b102ff0b40702"
    sha256 cellar: :any, arm64_tahoe:       "8e56c2f48f8e139fea84452abafd8a39f877d3e21e149539be109c409981494a"
    sha256 cellar: :any, arm64_sequoia:     "fb7f3026ebc287ead0b8f847365d7c1bc8704824e046ece75bdfeb344df1de0e"
    sha256 cellar: :any, arm64_linux:       "74d6a701e5889a414a53fcbe9e1e9fe3375685fdcf961275b5a51faee59fffc2"
    sha256 cellar: :any, x86_64_linux:      "52ee8e0a3a0685e1b01506d1aff6a5c00976713ac54ecf49f0d6a135e3fe839b"
  end

  depends_on "cmake" => :build
  depends_on "swig" => :build
  depends_on "coin3d"
  depends_on "pyside"
  depends_on "python@3.15"
  depends_on "qtbase"

  deny_network_access!

  def install
    site_packages = prefix/Language::Python.site_packages(python3)
    rpaths = [rpath(source: site_packages/"pivy"), rpath(source: site_packages/"pivy/gui")]

    system "cmake", "-S", ".", "-B", "build",
                    "-DCMAKE_INSTALL_RPATH=#{rpaths.join(";")}",
                    "-DPython_EXECUTABLE=#{python3}",
                    "-DPIVY_Python_SITEARCH=#{site_packages}",
                    "-DPIVY_USE_QT6=ON",
                    *std_cmake_args(find_framework: "FIRST")
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    # Set QT_QPA_PLATFORM to minimal to avoid error:
    # "This application failed to start because no Qt platform plugin could be initialized."
    ENV["QT_QPA_PLATFORM"] = "minimal"

    system python3, "-c", <<~PYTHON
      import shiboken6
      from pivy.quarter import QuarterWidget
      from pivy.sogui import SoGui
      assert SoGui.init("test") is not None
    PYTHON
  end
end
