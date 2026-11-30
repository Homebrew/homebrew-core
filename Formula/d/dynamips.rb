class Dynamips < Formula
  desc "Cisco 7200/3600/3725/3745/2600/1700 Router Emulator"
  homepage "https://github.com/GNS3/dynamips"
  url "https://github.com/GNS3/dynamips/archive/refs/tags/v0.2.26.tar.gz"
  sha256 "82f91d88e576909e8240a5c45ec6e59c595f4d2fe908d4cd438c5ba75963c8e2"
  license "GPL-2.0-only"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "80ce7082406ce554385eef92d44f748459c86b1a4f31416ee73d05841ff3a812"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "585f23f528aaf8c31a72386bd6000e532ece3ca65a7bce463355c42b14b1fb0c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "64b86745a50fb47e0b9e7a00eb3432e7ce236c8bd0e83a871d286ac7f1fd5197"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "37cb6a5d3f6ff881c11d4088b5bc9e34186bf079aff0c90478975e9501089dda"
    sha256 cellar: :any,                 arm64_linux:       "192db2ead4b9de85927be3e986f879c6c8a38cb71e37125833a69b8b3d2aa090"
    sha256 cellar: :any,                 x86_64_linux:      "f19920fedf409e70cf7a65cf60e77c62296541c0e3c0a9cb6af632e9276c404b"
  end

  depends_on "cmake" => :build

  uses_from_macos "libpcap"

  on_macos do
    # https://github.com/GNS3/dynamips/issues/142
    depends_on "libelf" => :build
  end

  on_linux do
    depends_on "elfutils"
  end

  deny_network_access!

  def install
    cmake_args = ["-DANY_COMPILER=1"]
    cmake_args << if OS.mac?
      "-DLIBELF_INCLUDE_DIRS=#{formula_opt_include("libelf")}/libelf"
    else
      "-DLIBELF_INCLUDE_DIRS=#{formula_opt_include("elfutils")}"
    end

    system "cmake", "-S", ".", "-B", "build", *cmake_args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"dynamips", "-e"
  end
end
