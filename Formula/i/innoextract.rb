class Innoextract < Formula
  desc "Tool to unpack installers created by Inno Setup"
  homepage "https://constexpr.org/innoextract/"
  license "Zlib"
  revision 15
  compatibility_version 1
  head "https://github.com/dscharrer/innoextract.git", branch: "master"

  stable do
    url "https://constexpr.org/innoextract/files/innoextract-1.9.tar.gz"
    sha256 "6344a69fc1ed847d4ed3e272e0da5998948c6b828cb7af39c6321aba6cf88126"

    # Backport commit to fix build with CMake 4
    patch do
      url "https://github.com/dscharrer/innoextract/commit/83d0bf4365b09ddd17dddb400ba5d262ddf16fb8.patch?full_index=1"
      sha256 "fe5299d1fdea5c66287aef2f70fee41d86aedc460c5b165da621d699353db07d"
      type :backport
    end

    # Fix build with `boost` 1.85.0 using merged, unreleased PR
    # PR ref: https://github.com/dscharrer/innoextract/pull/169
    patch do
      url "https://github.com/dscharrer/innoextract/commit/264c2fe6b84f90f6290c670e5f676660ec7b2387.patch?full_index=1"
      sha256 "f968a9c0521083dd4076ce5eed56127099a9c9888113fc50f476b914396045cc"
      type :backport
      resolves "https://github.com/dscharrer/innoextract/pull/169"
    end
  end

  livecheck do
    url :homepage
    regex(/href=.*?innoextract[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "a63120fbbc48c7913fa97a5177ab5af11823d9af305aec01cba509532227de86"
    sha256 cellar: :any, arm64_golden_gate: "b15c618cf8ae82b178afe9eaf5554d7e709206349262f30d8843cfe735053820"
    sha256 cellar: :any, arm64_tahoe:       "acd6afeb9cfb2ce85e4846762a77e1d22a3bff2b2a24c29342802b991004ddd1"
    sha256 cellar: :any, arm64_sequoia:     "61ae8150a014c9e2bcb69a8cb91b9d809a82b1eac59f6969797f8205b0a8252a"
    sha256 cellar: :any, arm64_linux:       "12c90a534652c4be91375a06570e6ba8d5b2738f5138ea9dbe89b571e209049b"
    sha256 cellar: :any, x86_64_linux:      "d4ae675ee813051a1f14b7df96c7511c1eb297065c9561e4a0623bf313538a60"
  end

  depends_on "cmake" => :build
  depends_on "boost"
  depends_on "xz"

  # Fix build with `boost` 1.89.0 using open PR
  patch do
    url "https://github.com/dscharrer/innoextract/commit/882796e0e9b134b02deeaae4bbfe92920adb6fe2.patch?full_index=1"
    sha256 "d5af3e86eb2b74bff559885440d330678e5dbb028ce165bb836ddb14224af201"
    type :unofficial
    resolves "https://github.com/dscharrer/innoextract/pull/199"
  end

  deny_network_access!

  def install
    # Reduce overlinking to zstd
    args = ["-DCMAKE_EXE_LINKER_FLAGS=-Wl,-dead_strip_dylibs"] if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"innoextract", "--version"
  end
end
