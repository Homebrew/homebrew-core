class Glslang < Formula
  desc "OpenGL and OpenGL ES reference compiler for shading languages"
  homepage "https://www.khronos.org/opengles/sdk/Reference-Compiler/"
  url "https://github.com/KhronosGroup/glslang/archive/refs/tags/16.7.0.tar.gz"
  sha256 "68b6beb0d4575fdac61b0530a46a427993543124f751fd08954048b4bf6ec04e"
  license all_of: ["BSD-3-Clause", "GPL-3.0-or-later", "MIT", "Apache-2.0"]
  compatibility_version 1
  head "https://github.com/KhronosGroup/glslang.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "900050128530031f22e99d1d77912f4730b8eae817b08fde87880da62e7e30d2"
    sha256 cellar: :any, arm64_golden_gate: "ba1cb6b9d31e8f0db399f3ce6e9df1fb1fd54c2c4443ca66e99df48f68842cb7"
    sha256 cellar: :any, arm64_tahoe:       "eeb20947e6d846a2f40ac4d4afce571b906baec2438aba538c7a4e3ebd2c23d7"
    sha256 cellar: :any, arm64_sequoia:     "ecda57417c066f3cbe3925ca7cebb4d1aec79eeec46b78893c18ddff76d6b04b"
    sha256 cellar: :any, arm64_linux:       "34129f077c968f9a5fdd0f05bbac42a78f765237d3a06a78c1926b14f9424576"
    sha256 cellar: :any, x86_64_linux:      "7420e67e821f9347dcf4be88090e79ff281d2d90cca1e533402c8fbc89597c5b"
  end

  depends_on "cmake" => :build
  depends_on "spirv-headers"
  depends_on "spirv-tools"

  uses_from_macos "python" => :build

  deny_network_access!

  def install
    args = %W[
      -DBUILD_EXTERNAL=OFF
      -DALLOW_EXTERNAL_SPIRV_TOOLS=ON
      -DBUILD_SHARED_LIBS=ON
      -DENABLE_CTEST=OFF
      -DENABLE_OPT=ON
      -DCMAKE_INSTALL_RPATH=#{rpath}
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.frag").write <<~EOS
      #version 110
      void main() {
        gl_FragColor = vec4(1.0, 1.0, 1.0, 1.0);
      }
    EOS

    (testpath/"test.vert").write <<~EOS
      #version 110
      void main() {
          gl_Position = gl_ModelViewProjectionMatrix * gl_Vertex;
      }
    EOS

    system bin/"glslangValidator", "-i", testpath/"test.vert", testpath/"test.frag"
  end
end
