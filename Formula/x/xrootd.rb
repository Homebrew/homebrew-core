class Xrootd < Formula
  desc "High performance, scalable, fault-tolerant access to data"
  homepage "https://xrootd.org/"
  url "https://github.com/xrootd/xrootd/releases/download/v6.2.2/xrootd-6.2.2.tar.gz"
  sha256 "8dfee49a75d7a30b7597c69d2f72c35c91be730a68b33e8a544e64d707aca207"
  license "LGPL-3.0-or-later"
  compatibility_version 1
  head "https://github.com/xrootd/xrootd.git", branch: "master"

  bottle do
    manifest_sha256 "81e25f3ecb55ed52bea0a23c35f6b46af4776a40415b43115f0a8c49b73d3fb5"
    sha256 cellar: :any, arm64_golden_gate: "a730271a33893af6a8c74030ccbbf194acdd4e8f106c4482a9e951dfcbbf7da7"
    sha256 cellar: :any, arm64_tahoe:       "3a6b57c62fdf22f0403a7e8c8670e63c843380c83c02c895e31d75d9ff89d41d"
    sha256 cellar: :any, arm64_sequoia:     "b4cb66800f5befd7ea101b867870511e7449b7bcdbd864a76e49bb06128f45fd"
    sha256 cellar: :any, arm64_linux:       "aefd5625d3cb5c1a1bd06522baf60bc041d2da91121e436d261fa91b5284c55f"
    sha256 cellar: :any, x86_64_linux:      "96ea6cdd4f29aa7c0a2cb56d83b790c8780e97e4394a42e7f0026aa61df07225"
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
    depends_on "util-linux" # for libuuid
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
