class Libsolv < Formula
  desc "Library for solving packages and reading repositories"
  homepage "https://github.com/openSUSE/libsolv"
  url "https://github.com/openSUSE/libsolv/archive/refs/tags/0.7.42.tar.gz"
  sha256 "01d30c5c60c2f07f6f9427d325ab34d6414e5c6a812b1008cb469fb05e4c310d"
  license "BSD-3-Clause"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "bc5a109057fd0ed3af6004c6385a6e01eb19aa6267907af340c6a333e2cb2b7f"
    sha256 cellar: :any, arm64_golden_gate: "ccf6fb6f66c659160ce249fe4214b1b3e7f2231ce5e47fcd10e56beb09f50ed7"
    sha256 cellar: :any, arm64_tahoe:       "d36590f7e091b1f51987dc868d6c4905339e54b18f365c87de93c007ca4c70ca"
    sha256 cellar: :any, arm64_sequoia:     "7d361590e7f135fab9a7cd7298191cb88d6280fcd0e6cf1196303170bf74917b"
    sha256 cellar: :any, arm64_linux:       "4b6eb40eb6e68d0ee902969c65bc12e1d766fb822109485a34c37c85878dff90"
    sha256 cellar: :any, x86_64_linux:      "4c000f1bc0a428db0ccfd0d3dd4831bea8de6ee167f14580ec647734b98dc05d"
  end

  depends_on "cmake" => :build
  depends_on "rpm"
  depends_on "xz"
  depends_on "zstd"

  uses_from_macos "bzip2"
  uses_from_macos "expat"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    args = %W[
      -DENABLE_STATIC=ON
      -DENABLE_SUSEREPO=ON
      -DENABLE_COMPS=ON
      -DENABLE_HELIXREPO=ON
      -DENABLE_DEBIAN=ON
      -DENABLE_MDKREPO=ON
      -DENABLE_ARCHREPO=ON
      -DENABLE_CUDFREPO=ON
      -DENABLE_CONDA=ON
      -DENABLE_APPDATA=ON
      -DMULTI_SEMANTICS=ON
      -DENABLE_LZMA_COMPRESSION=ON
      -DENABLE_BZIP2_COMPRESSION=ON
      -DENABLE_ZSTD_COMPRESSION=ON
      -DENABLE_ZCHUNK_COMPRESSION=ON
      -DENABLE_RPMDB=ON
      -DENABLE_RPMMD=ON
      -DENABLE_RPMPKG=ON
      -DCMAKE_INSTALL_RPATH=#{rpath}
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <solv/pool.h>
      #include <solv/repo.h>

      int main(int argc, char **argv) {
        Pool *pool = pool_create();

        Repo *repo = repo_create(pool, "test");

        pool_free(pool);
      }
    CPP
    system ENV.cc, "test.cpp", "-I#{include}", "-L#{lib}", "-lsolv", "-o", "test"
    system "./test"
  end
end
