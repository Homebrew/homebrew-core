class Librealsense < Formula
  desc "Intel RealSense D400 series and SR300 capture"
  homepage "https://github.com/realsenseai/librealsense"
  url "https://github.com/realsenseai/librealsense/archive/refs/tags/v2.59.2.tar.gz"
  sha256 "a41a1533795c582ea12ba652ac6fe7cb97eed08fe9c91ba4fefed5bc044bc88c"
  license "Apache-2.0"
  revision 1
  compatibility_version 2
  head "https://github.com/realsenseai/librealsense.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "da02a9212e4a957c6ea4bca7d40525c0dba85d0f0d10a01865eaa305322fd69b"
    sha256 cellar: :any, arm64_golden_gate: "a6ff40e0ab5bc1fe4efc13afa08a5ab8d43aa488487bf656a4c65618bba3e2ac"
    sha256 cellar: :any, arm64_tahoe:       "27402679e911de27899a3643b3a7c96d98a62a31832571423d86303b6af35d4f"
    sha256 cellar: :any, arm64_sequoia:     "9b63d4c8a4da48c187c02ac0cac498af0892f803cc805aec179683da292c93e3"
    sha256 cellar: :any, arm64_linux:       "f2fcd91c0d0a1c6902421b11762342db70f7c2d16e7ffdf2ea76594991702a7d"
    sha256 cellar: :any, x86_64_linux:      "8bde07365aaa099b1241047f3baf40cedaeabd9441b10e7c2d1353decf7cdfe9"
  end

  depends_on "cmake" => :build
  depends_on "nlohmann-json" => :build
  depends_on "pkgconf" => :build
  depends_on "glfw"
  depends_on "libusb"
  depends_on "lz4"

  on_linux do
    depends_on "mesa"
    depends_on "mesa-glu"
    depends_on "systemd"
  end

  resource "fastcdr" do
    url "https://github.com/eProsima/Fast-CDR/archive/refs/tags/v1.0.25.tar.gz"
    sha256 "57c39a86aa852a7fd5c496bc6e18ffe097b8402fac070e2c3ecb601d804cc15d"

    livecheck do
      url "https://raw.githubusercontent.com/realsenseai/librealsense/refs/tags/v#{LATEST_VERSION}/CMake/external_fastcdr.cmake"
      regex(/--branch v?(\d+(?:\.\d+)+)/i)
    end
  end

  deny_network_access!

  def install
    (buildpath/"build/third-party/fastcdr").install resource("fastcdr")

    # Disable rosbag2 which requires bundled copies of libdeflate, sqlite and yaml-cpp
    args = %W[
      -DBUILD_ROSBAG2=OFF
      -DBUILD_WITH_OPENMP=OFF
      -DCMAKE_CXX_STANDARD=17
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DCHECK_FOR_UPDATES=OFF
      -DENABLE_AI_ASSISTANT=OFF
      -DENABLE_CCACHE=OFF
      -DENABLE_STATS=OFF
      -DUSE_EXTERNAL_LZ4=ON
      -DUSE_EXTERNAL_NLOHMANN_JSON=ON
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <librealsense2/rs.h>
      #include <stdio.h>
      int main()
      {
        printf(RS2_API_VERSION_STR);
        return 0;
      }
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-o", "test"
    assert_equal version.to_s, shell_output("./test").strip
  end
end
