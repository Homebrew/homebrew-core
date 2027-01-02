class Xrootd < Formula
  desc "High performance, scalable, fault-tolerant access to data"
  homepage "https://xrootd.org/"
  url "https://github.com/xrootd/xrootd/releases/download/v6.2.3/xrootd-6.2.3.tar.gz"
  sha256 "72451cc978e40c1c91c43b900b46d15d685211a3d84c61476e737bb8a416258d"
  license "LGPL-3.0-or-later"
  revision 1
  compatibility_version 1
  head "https://github.com/xrootd/xrootd.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "01605871738641c1f42138ac440e63593365066ee9b34510a6ba9f1391925aae"
    sha256 cellar: :any, arm64_golden_gate: "725cedc583543ecf406fbf13b99cdef80e32ca944ce8d7a83b970352e8f69023"
    sha256 cellar: :any, arm64_tahoe:       "8d076938766a7a0ae9effb0f14f11dd0ee308d6b04f33f0730a03a21c0bdeb41"
    sha256 cellar: :any, arm64_sequoia:     "d3a6e37343015045cf1e35f0fce09daa004df00b31b6b8546bd5e8103c055584"
    sha256 cellar: :any, arm64_linux:       "3ef1304164ce65661908f4c7918829de989453a594ba5749f5d63055194cd262"
    sha256 cellar: :any, x86_64_linux:      "262834ab4e830be232fbd3fe916c485e83a79bef1dda3a4734709c83119b3947"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "python-setuptools" => :build
  depends_on "python@3.15" => [:build, :test]
  depends_on "davix"
  depends_on "krb5"
  depends_on "libzip"
  depends_on "openssl@4"
  depends_on "readline"

  uses_from_macos "curl"
  uses_from_macos "libxcrypt"
  uses_from_macos "libxml2"

  on_linux do
    depends_on "libuuid"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    args = %W[
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DFORCE_ENABLED=ON
      -DENABLE_FUSE=OFF
      -DENABLE_HTTP=ON
      -DENABLE_KRB5=ON
      -DENABLE_MACAROONS=OFF
      -DENABLE_PYTHON=ON
      -DPython_EXECUTABLE=#{python3}
      -DENABLE_READLINE=ON
      -DENABLE_SCITOKENS=OFF
      -DENABLE_TESTS=OFF
      -DENABLE_VOMS=OFF
      -DENABLE_XRDCL=ON
      -DENABLE_XRDCLHTTP=ON
      -DENABLE_XRDEC=OFF
      -DXRDCL_LIB_ONLY=OFF
      -DXRDCL_ONLY=OFF
    ]
    if OS.mac?
      args << "-DCMAKE_OSX_DEPLOYMENT_TARGET=#{MacOS.version}.0"
      ENV["MACOSX_DEPLOYMENT_TARGET"] = "#{MacOS.version}.0"
    end

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/xrootd -v 2>&1")

    system python3, "-c", <<~PYTHON
      import XRootD
      from XRootD import client
    PYTHON
  end
end
