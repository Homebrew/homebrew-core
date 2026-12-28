class OpenSceneGraph < Formula
  desc "3D graphics toolkit"
  homepage "https://github.com/openscenegraph/OpenSceneGraph"
  license "LGPL-2.1-or-later" => { with: "WxWindows-exception-3.1" }
  revision 2
  compatibility_version 1
  head "https://github.com/openscenegraph/OpenSceneGraph.git", branch: "master"

  stable do
    url "https://github.com/openscenegraph/OpenSceneGraph/archive/refs/tags/OpenSceneGraph-3.6.5.tar.gz"
    sha256 "aea196550f02974d6d09291c5d83b51ca6a03b3767e234a8c0e21322927d1e12"

    # patch to fix build from source when asio library is present
    patch do
      url "https://github.com/openscenegraph/OpenSceneGraph/commit/21f5a0adfb57dc4c28b696e93beface45de28194.patch?full_index=1"
      sha256 "d1e4e33b50ab006420417c7998d7e0d43d0349e6f407b5eb92a3fc6636523fbf"
      type :backport
    end

    # Backport support for newer CMake
    patch do
      url "https://github.com/openscenegraph/OpenSceneGraph/commit/8cead3e3340e521726127e1c7aa802c1a37b6214.patch?full_index=1"
      sha256 "1afca36250b56d6cd96f29ecab57cf534116104a03f84e223c54eb5a17493369"
      type :backport
    end
  end

  bottle do
    rebuild 3
    manifest_sha256 "b948dad41b0f85203d29ba75663fece40d0a47c0b70d67237f6839820332155b"
    sha256               arm64_golden_gate: "d1d06ed18fc0016beb61a6374b0fcda07580de5fbe967b0b326600dbf60eef40"
    sha256               arm64_tahoe:       "55162ad95d7420b4d9ae6c8389e27e649ed27f293b61f0965ea6f7651ade4da8"
    sha256               arm64_sequoia:     "275d3e0bd3be89c77ec0bb1454c57107474afedc9d8a4e444e327b20f0f01ba0"
    sha256               arm64_linux:       "a424dfb3b57384cdc2e7187aac7fcf62a041f120f68e065e0a43d7e4a12ce2fe"
    sha256 cellar: :any, x86_64_linux:      "5d253a7ab4b6c67be5c200d864f18942c58f2efac507b19d74d4cd0cfb518ca4"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build

  depends_on "fontconfig"
  depends_on "freetype"

  uses_from_macos "curl"

  on_linux do
    depends_on "cairo"
    depends_on "giflib"
    depends_on "glib"
    depends_on "jpeg-turbo"
    depends_on "libglvnd"
    depends_on "libpng"
    depends_on "librsvg"
    depends_on "libx11"
    depends_on "libxinerama"
    depends_on "libxrandr"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    args = %W[
      -DCMAKE_DISABLE_FIND_PACKAGE_FFmpeg=ON
      -DCMAKE_DISABLE_FIND_PACKAGE_GDAL=ON
      -DCMAKE_DISABLE_FIND_PACKAGE_Jasper=ON
      -DCMAKE_DISABLE_FIND_PACKAGE_OpenEXR=ON
      -DCMAKE_DISABLE_FIND_PACKAGE_SDL=ON
      -DCMAKE_DISABLE_FIND_PACKAGE_TIFF=ON
      -DCMAKE_INSTALL_RPATH=#{rpath}
    ]

    if OS.mac?
      # Adding RPATH to hide `brew linkage` failure. Not using CMAKE_INSTALL_RPATH
      # to preserve upstream RPATH handling and to only add RPATH to plugins
      args += %W[
        -DCMAKE_MODULE_LINKER_FLAGS=-Wl,-rpath,#{loader_path}/..
        -DCMAKE_OSX_ARCHITECTURES=#{Hardware::CPU.arch}
        -DOSG_DEFAULT_IMAGE_PLUGIN_FOR_OSX=imageio
        -DOSG_WINDOWING_SYSTEM=Cocoa
      ]
    end

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <iostream>
      #include <osg/Version>
      using namespace std;
      int main() {
          cout << osgGetVersion() << endl;
          return 0;
      }
    CPP
    system ENV.cxx, "test.cpp", "-I#{include}", "-L#{lib}", "-losg", "-o", "test"
    assert_match version.to_s, shell_output("./test")
  end
end
