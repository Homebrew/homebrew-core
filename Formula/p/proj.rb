class Proj < Formula
  desc "Cartographic Projections Library"
  homepage "https://proj.org/"
  url "https://github.com/OSGeo/PROJ/releases/download/9.9.1/proj-9.9.1.tar.gz"
  mirror "https://download.osgeo.org/proj/proj-9.9.1.tar.gz"
  sha256 "26b62002f5ab5c8b0ea77172b7dcff32e01a69b080e473f3a3b8bf2de5e23fc6"
  license "MIT"
  compatibility_version 1
  head "https://github.com/OSGeo/proj.git", branch: "master"

  livecheck do
    url "https://download.osgeo.org/proj/"
    regex(/href=.*?proj[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "9068d33eb5219b3bfa4e906c49e1c7d822318d1017610838b39d618896bdce81"
    sha256 arm64_golden_gate: "7cee244920611713cdb937f547278474ade6746d0e16c6c275a19c845a5d0c76"
    sha256 arm64_tahoe:       "cfe584ae867076b7339a28d73e1d1aa17382076fdd65d0641d2ad38ae63cb88c"
    sha256 arm64_sequoia:     "48a113925ce4d4a4b712f998685fced78cb4868c479560ad937587b0ba37dbad"
    sha256 arm64_linux:       "f9f15166b41f43e2115e3125965301ebda830ba3709d633427a2e3b3a935297f"
    sha256 x86_64_linux:      "a4860e6a584ec0e327665e72255dd08c1db88759d695fc7280c2cb882217b046"
  end

  depends_on "cmake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build
  depends_on "libtiff"

  uses_from_macos "curl"
  uses_from_macos "sqlite"

  conflicts_with "blast", because: "both install a `libproj.a` library"

  skip_clean :la

  # The datum grid files are required to support datum shifting
  resource "proj-data" do
    url "https://github.com/OSGeo/PROJ-data/releases/download/1.26.0/proj-data-1.26.zip"
    mirror "https://download.osgeo.org/proj/proj-data-1.26.zip"
    sha256 "e7f4bdd9bb5a0eece9fff9cb1459192304df515054ac18a6ffae1072c1eb8533"

    livecheck do
      url "https://download.osgeo.org/proj/"
      regex(/href=.*?proj-data[._-]v?(\d+(?:\.\d+)+)\.zip/i)
    end
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args, "-DCMAKE_INSTALL_RPATH=#{rpath}"
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    system "cmake", "-S", ".", "-B", "static", *std_cmake_args, "-DBUILD_SHARED_LIBS=OFF"
    system "cmake", "--build", "static"
    lib.install Dir["static/lib/*.a"]
    resource("proj-data").stage do
      cp_r Dir["*"], pkgshare
    end
  end

  test do
    (testpath/"test").write <<~EOS
      45d15n 71d07w Boston, United States
      40d40n 73d58w New York, United States
      48d51n 2d20e Paris, France
      51d30n 7'w London, England
    EOS
    match = <<~EOS
      -4887590.49\t7317961.48 Boston, United States
      -5542524.55\t6982689.05 New York, United States
      171224.94\t5415352.81 Paris, France
      -8101.66\t5707500.23 London, England
    EOS

    output = shell_output("#{bin}/proj +proj=poly +ellps=clrk66 -r #{testpath}/test")
    assert_equal match, output
  end
end
