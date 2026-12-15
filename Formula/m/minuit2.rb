class Minuit2 < Formula
  desc "Physics analysis tool for function minimization"
  homepage "https://root.cern.ch/doc/master/Minuit2Page.html"
  url "https://root.cern.ch/download/root_v6.42.02.source.tar.gz"
  sha256 "84d504194a60e1261ef268a28ade03b87ba25492695b781f91a3a2f5ef1522bd"
  license "LGPL-2.1-or-later"
  head "https://github.com/root-project/root.git", branch: "master"

  livecheck do
    formula "root"
  end

  bottle do
    manifest_sha256 "4c2e4bcea0f0334b0714a5cd409ddf164d168c3a90422c68aed7629f0ae210da"
    sha256 cellar: :any, arm64_golden_gate: "e48ea79ce3a124da9207dd9f9eb69c4f8cca7c4807d30237f7f3306d06a6e14f"
    sha256 cellar: :any, arm64_tahoe:       "8c2ba0ddf7a9475652447903015fe1dd25b2b52c4aa57da7720674c764967fcb"
    sha256 cellar: :any, arm64_sequoia:     "a459cc146689f5c88d792e55513274e83647af5041b98f4f53b83d1328f073fb"
    sha256 cellar: :any, arm64_linux:       "0d2af177c48f9ee8bf060c7f1ee8250d1dc3eb13f2ac3540fcdafa5185104c54"
    sha256 cellar: :any, x86_64_linux:      "d2c4ff2acc54bd4615175df9dbde59fdfc4ca846a2df14bc35c467bae4ab469a"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", "math/minuit2", "-B", "build/shared", *std_cmake_args,
                    "-Dminuit2_standalone=ON", "-DCMAKE_CXX_FLAGS='-std=c++14'", "-DBUILD_SHARED_LIBS=ON",
                    "-DCMAKE_INSTALL_RPATH=#{rpath}"
    system "cmake", "--build", "build/shared"
    system "cmake", "--install", "build/shared"

    system "cmake", "-S", "math/minuit2", "-B", "build/static", *std_cmake_args,
                    "-Dminuit2_standalone=ON", "-DCMAKE_CXX_FLAGS='-std=c++14'", "-DBUILD_SHARED_LIBS=OFF"
    system "cmake", "--build", "build/static"
    lib.install Dir["build/static/lib/libMinuit2*.a"]

    pkgshare.install "math/minuit2/test/MnTutorial"
  end

  test do
    cp Dir[pkgshare/"MnTutorial/{Quad1FMain.cxx,Quad1F.h}"], testpath
    system ENV.cxx, "-std=c++14", "Quad1FMain.cxx", "-o", "test", "-I#{include}/Minuit2", "-L#{lib}", "-lMinuit2"
    assert_match "par0: -8.26907e-11 -1 1", shell_output("./test")
  end
end
