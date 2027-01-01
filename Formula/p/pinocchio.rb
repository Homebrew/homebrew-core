class Pinocchio < Formula
  desc "Efficient and fast C++ library implementing Rigid Body Dynamics algorithms"
  homepage "https://stack-of-tasks.github.io/pinocchio"
  url "https://github.com/stack-of-tasks/pinocchio/releases/download/v4.2.0/pinocchio-4.2.0.tar.gz"
  sha256 "2c365a54e800238c8696fd95a7f9a336dd409f1fb418e16817add7842e0b7afe"
  license "BSD-2-Clause"
  revision 1
  head "https://github.com/stack-of-tasks/pinocchio.git", branch: "devel"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "de8200be9a50f2e3e88636ce22d81ce8398f83c7b7e6b65f404a1053ea5e990c"
    sha256 cellar: :any, arm64_golden_gate: "fbe0dc15960c44590ef134eddd8e430f9060ce933481c5b5352cba535c0e5424"
    sha256 cellar: :any, arm64_tahoe:       "b4695c51a73a9b74ffbf6a444761ad811cdb504331018f718ffa2f6226d8f591"
    sha256 cellar: :any, arm64_sequoia:     "a9493291ce7b50c825d2b64b39038778a0ff25d166875dcfa59ca0f016d4898d"
    sha256 cellar: :any, arm64_linux:       "73e4d6ad36d36872a77add21db7aac616543ab7359360a4a28c9c0378c32ee4c"
    sha256 cellar: :any, x86_64_linux:      "3b19a831d983968ab8eae780054eeb7f2753bd517069f1a887582c574fe1be4e"
  end

  depends_on "cmake" => :build
  depends_on "doxygen" => :build
  depends_on "pkgconf" => :build
  depends_on "pybind11" => :build

  depends_on "boost"
  depends_on "boost-python3"
  depends_on "coal"
  depends_on "console_bridge"
  depends_on "eigen"
  depends_on "eigenpy"
  depends_on "python@3.15"
  depends_on "urdfdom"

  on_macos do
    depends_on "octomap"
  end

  # Allow building with Boost 1.92.0. Can be dropped once upstream replaces Boost.Python with nanobind
  # Ref: https://github.com/stack-of-tasks/pinocchio/pull/2873
  patch :DATA

  deny_network_access!

  def install
    if build.head?
      system "git", "submodule", "update", "--init"
      system "git", "pull", "--unshallow", "--tags"
    end

    args = %W[
      -DPYTHON_EXECUTABLE=#{python3}
      -DBUILD_UNIT_TESTS=OFF
      -DBUILD_WITH_COLLISION_SUPPORT=ON
    ]
    args << "-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-rpath,#{rpath}" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system python3, "-c", <<~PYTHON
      import pinocchio
      model = pinocchio.Model()
      data = model.createData()
      assert model.nv == 0 and model.nq == 0
    PYTHON
  end
end

__END__
diff --git a/include/pinocchio/src/parsers/graph/geometries.hxx b/include/pinocchio/src/parsers/graph/geometries.hxx
index ade2ba270..1577f9143 100644
--- a/include/pinocchio/src/parsers/graph/geometries.hxx
+++ b/include/pinocchio/src/parsers/graph/geometries.hxx
@@ -32,6 +32,11 @@ namespace pinocchio
       : path(name_path)
       {
       }
+
+      bool operator==(const Mesh & other) const
+      {
+        return path == other.path;
+      }
     };
 
     struct Box
@@ -43,6 +48,11 @@ namespace pinocchio
       : size(size)
       {
       }
+
+      bool operator==(const Box & other) const
+      {
+        return size == other.size;
+      }
     };
 
     struct Cylinder
@@ -54,6 +64,11 @@ namespace pinocchio
       : size(size)
       {
       }
+
+      bool operator==(const Cylinder & other) const
+      {
+        return size == other.size;
+      }
     };
 
     struct Capsule
@@ -65,6 +80,11 @@ namespace pinocchio
       : size(size)
       {
       }
+
+      bool operator==(const Capsule & other) const
+      {
+        return size == other.size;
+      }
     };
 
     struct Sphere
@@ -76,6 +96,11 @@ namespace pinocchio
       : radius(r)
       {
       }
+
+      bool operator==(const Sphere & other) const
+      {
+        return radius == other.radius;
+      }
     };
 
     typedef boost::variant<Mesh, Box, Cylinder, Capsule, Sphere> GeomVariant;
@@ -111,6 +136,13 @@ namespace pinocchio
       , geometry(geom)
       {
       }
+
+      bool operator==(const Geometry & other) const
+      {
+        return name == other.name && type == other.type && scale == other.scale
+               && color == other.color && placement == other.placement
+               && geometry == other.geometry;
+      }
     };
   } // namespace graph
 } // namespace pinocchio
