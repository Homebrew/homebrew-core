class BoostMpi < Formula
  desc "C++ library for C++/MPI interoperability"
  homepage "https://www.boost.org/"
  url "https://github.com/boostorg/boost/releases/download/boost-1.93.0/boost-1.93.0-b2-nodocs.tar.xz"
  sha256 "1baff5ff15cf3a36b09711761b2487bab4ad8a32b752419e60ea0c99ee04320f"
  license "BSL-1.0"
  head "https://github.com/boostorg/boost.git", branch: "master"

  livecheck do
    formula "boost"
  end

  bottle do
    manifest_sha256 "f3ff54a6b529c8aecc0370ac809c88b155901940b2493525d970fa43b0aa6387"
    sha256               arm64_golden_gate: "772f573aeba277b5fb4c07c3d3cdec30893ebd317e61dd551e90b4344be35dd4"
    sha256               arm64_tahoe:       "f426514c738a03c9153d51eef34c073bce2be2afbfe3beab1afb0ddb86e052b2"
    sha256               arm64_sequoia:     "ac0ca0a1ffd925f4b636a6bc2d0b22f20eafaa58d1f1b7d9bb7cfbb098a4bb5a"
    sha256 cellar: :any, arm64_linux:       "66a9120835c120e69011702100cf7cd0dce7e13315df6c43d8b4010f9dff656a"
    sha256 cellar: :any, x86_64_linux:      "a8c47c2cb9f64c9d8381a09bf19f98608c1cb0262c75b84aae2d8da8b6399405"
  end

  # Test with cmake to avoid issues like:
  # https://github.com/Homebrew/homebrew-core/issues/67285
  depends_on "cmake" => :test
  depends_on "boost"
  depends_on "open-mpi"

  allow_network_access! :test

  def install
    # "layout" should be synchronized with boost
    args = %W[
      -d2
      -j#{ENV.make_jobs}
      --layout=system
      --user-config=user-config.jam
      install
      threading=multi
      link=shared,static
    ]

    # Keep cxxflags aligned with `boost`
    args << "cxxflags=-std=c++17"
    args << "cxxflags=-stdlib=libc++" << "linkflags=-stdlib=libc++" if ENV.compiler == :clang

    # Avoid linkage to boost container and graph modules
    # Issue ref: https://github.com/boostorg/boost/issues/985
    args << "linkflags=-Wl,-dead_strip_dylibs" if OS.mac?

    toolset = OS.mac? ? "darwin" : "gcc"
    (buildpath/"user-config.jam").write <<~JAM
      using #{toolset} : : #{ENV.cxx} ;
      using mpi ;
    JAM

    system "./bootstrap.sh", "--prefix=#{prefix}", "--libdir=#{lib}", "--with-libraries=mpi"

    system "./b2",
           "--prefix=install-mpi",
           "--libdir=install-mpi/lib",
           *args

    lib.install Dir["install-mpi/lib/*mpi*"]
    (lib/"cmake").install Dir["install-mpi/lib/cmake/*mpi*"]

    if OS.mac?
      # libboost_mpi links to libboost_serialization, which comes from the main boost formula
      MachO::Tools.change_install_name("#{lib}/libboost_mpi.dylib",
                                       "libboost_serialization.dylib",
                                       "#{formula_opt_lib("boost")}/libboost_serialization.dylib")
    end
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <boost/mpi.hpp>
      #include <iostream>
      #include <boost/serialization/string.hpp>
      namespace mpi = boost::mpi;

      int main(int argc, char* argv[])
      {
        mpi::environment env(argc, argv);
        mpi::communicator world;

        if (world.rank() == 0) {
          world.send(1, 0, std::string("Hello"));
          std::string msg;
          world.recv(1, 1, msg);
          std::cout << msg << "!" << std::endl;
        } else {
          std::string msg;
          world.recv(0, 0, msg);
          std::cout << msg << ", ";
          std::cout.flush();
          world.send(0, 1, std::string("world"));
        }

        return 0;
      }
    CPP

    boost = Formula["boost"]
    args = ["-L#{lib}",
            "-L#{boost.lib}",
            "-lboost_mpi",
            "-lboost_serialization",
            "-std=c++17"]

    if OS.linux?
      args << "-Wl,-rpath,#{lib}"
      args << "-Wl,-rpath,#{boost.lib}"
    end

    system "mpic++", "test.cpp", *args, "-o", "test"
    system "mpirun", "-np", "2", "./test"

    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 4.0)
      find_package(Boost COMPONENTS mpi REQUIRED)
    CMAKE
    system "cmake", "-S", ".", "-B", "build", "-Wno-author"
  end
end
