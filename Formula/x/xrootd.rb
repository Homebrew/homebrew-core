class Xrootd < Formula
  desc "High performance, scalable, fault-tolerant access to data"
  homepage "https://xrootd.org/"
  url "https://github.com/xrootd/xrootd/releases/download/v6.2.3/xrootd-6.2.3.tar.gz"
  sha256 "72451cc978e40c1c91c43b900b46d15d685211a3d84c61476e737bb8a416258d"
  license "LGPL-3.0-or-later"
  compatibility_version 1
  head "https://github.com/xrootd/xrootd.git", branch: "master"

  bottle do
    manifest_sha256 "676cff58dfebe9dbf0148e64dc9c2c6e3fc98fd455255a692e4736e0db373e3d"
    sha256 cellar: :any, arm64_golden_gate: "549fa5481c13b5e5fa8259d3866b0e13a9667c8b77474d240d6baaa0231f0f47"
    sha256 cellar: :any, arm64_tahoe:       "bbc6e9d65bbfa639f5d3e1dadedac401bd2ac62137089f86508c381e12f32461"
    sha256 cellar: :any, arm64_sequoia:     "9ce144169c253fc2579d0c82ac1b88d9c660371fa3673f210aab876226be9eee"
    sha256 cellar: :any, arm64_linux:       "6cef98583bc1a5ce7f9083cc7f1e454976302ae654e988b0881ae826d1f94da6"
    sha256 cellar: :any, x86_64_linux:      "812831ca586ce3d0d05ead18c90de60ea4d986efe4741879e74800ce77559e48"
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
