class Clipper2 < Formula
  desc "Polygon clipping and offsetting library"
  homepage "https://github.com/PolyClipping/Clipper2"
  url "https://github.com/PolyClipping/Clipper2/archive/refs/tags/Clipper2_3.0.0.tar.gz"
  sha256 "034896ab4df4d89d925ef7c2a0acf17647f31987b7d3924df9d2dfe5f0a834ad"
  license "BSL-1.0"
  compatibility_version 2
  head "https://github.com/PolyClipping/Clipper2.git", branch: "main"

  livecheck do
    url :stable
    regex(/^Clipper2[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "5b4abc3e3afe3ba5425f9e2a39c3dd759cbe45c312e8c2cbd3e3a14041f0cdbc"
    sha256 cellar: :any, arm64_golden_gate: "fb32201109421db5eb973276c8f300a99db0ba1268f3343d0618579b52c3acd2"
    sha256 cellar: :any, arm64_tahoe:       "ca055f3774648c1badec09aa48ec3940e94cb176406de6eb2766c7942c93d7f7"
    sha256 cellar: :any, arm64_sequoia:     "7985e6711530ac376064567e760595351a15f8003260aeb0f798a5b2ce507192"
    sha256 cellar: :any, arm64_linux:       "ff26a431597f8bd2280355a61d9f094ac34ef63adb37b7b5c335466caa04aff6"
    sha256 cellar: :any, x86_64_linux:      "3d22c9fcde076482ece934b05bced9d2668adf688902137a57a9edf10d8b84cf"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    args = %w[
      -DCLIPPER2_EXAMPLES=OFF
      -DCLIPPER2_TESTS=OFF
      -DBUILD_SHARED_LIBS=ON
    ]
    system "cmake", "-S", "CPP", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    inreplace "CPP/Examples/SimpleClipping/SimpleClipping.cpp" do |s|
      s.gsub! "\"../../Utils/clipper.svg.h\"", "\"clipper.svg.h\""
      s.gsub! "\"../../Utils/clipper.svg.utils.h\"", "\"clipper.svg.utils.h\""
    end

    pkgshare.install "CPP/Examples/SimpleClipping/SimpleClipping.cpp",
                     "CPP/Utils/clipper.svg.cpp",
                     "CPP/Utils/clipper.svg.h",
                     "CPP/Utils/clipper.svg.utils.h"
  end

  test do
    system ENV.cxx, pkgshare/"SimpleClipping.cpp", pkgshare/"clipper.svg.cpp",
                    "-std=c++17", "-I#{include}", "-L#{lib}", "-lClipper2",
                    "-o", "test"
    system "./test"
    refute_empty (testpath/"Intersect Paths.SVG").read
  end
end
