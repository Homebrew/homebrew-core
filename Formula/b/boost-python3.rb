class BoostPython3 < Formula
  desc "C++ library for C++/Python3 interoperability"
  homepage "https://www.boost.org/"
  url "https://github.com/boostorg/boost/releases/download/boost-1.93.0/boost-1.93.0-b2-nodocs.tar.xz"
  sha256 "1baff5ff15cf3a36b09711761b2487bab4ad8a32b752419e60ea0c99ee04320f"
  license "BSL-1.0"
  compatibility_version 3
  head "https://github.com/boostorg/boost.git", branch: "master"

  livecheck do
    formula "boost"
  end

  bottle do
    manifest_sha256 "70b3886a777348a9bdfe5a8cd18c58d74802d9b5e58977c7deac8860eb74479e"
    sha256 cellar: :any, arm64_golden_gate: "22ef744071c44ba0fdd9af3b21e460375ef7865745a43161e9ff8a0cd574ada4"
    sha256 cellar: :any, arm64_tahoe:       "c0d170f72eb34ec2b880626be172015e4f9873ca1df1b5722f708e0634cece13"
    sha256 cellar: :any, arm64_sequoia:     "67b34a42f8ce3f9df3226c2bad929c7df5ffaf2a0c662179012d97663231b09b"
    sha256 cellar: :any, arm64_linux:       "e1fbb6f798d5db6773d734b177f0516a401d8d5b02d95136480400d81388009e"
    sha256 cellar: :any, x86_64_linux:      "d38f096ededb297638ca293816aa60b5b3a9f57cd3003a0388ad4e770fc3e35a"
  end

  depends_on "numpy" => :build
  depends_on "boost"
  depends_on "python@3.15"

  deny_network_access!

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

    # disable python detection in bootstrap.sh; it guesses the wrong include
    # directory for Python 3 headers, so we configure python manually in
    # user-config.jam below.
    inreplace "bootstrap.sh", "using python", "#using python"

    pyver = Language::Python.major_minor_version python3
    py_prefix = if OS.mac?
      Formula["python@#{pyver}"].opt_frameworks/"Python.framework/Versions"/pyver
    else
      formula_opt_prefix("python@#{pyver}")
    end

    # Force boost to compile with the desired compiler
    toolset = OS.mac? ? "darwin" : "gcc"
    (buildpath/"user-config.jam").write <<~EOS
      using #{toolset} : : #{ENV.cxx} ;
      using python : #{pyver}
                   : #{python3}
                   : #{py_prefix}/include/python#{pyver}
                   : #{py_prefix}/lib ;
    EOS

    system "./bootstrap.sh", "--prefix=#{prefix}",
                             "--libdir=#{lib}",
                             "--with-libraries=python",
                             "--with-python=#{python3}",
                             "--with-python-root=#{py_prefix}"

    system "./b2", "--build-dir=build-python3",
                   "--stagedir=stage-python3",
                   "--libdir=install-python3/lib",
                   "--prefix=install-python3",
                   "python=#{pyver}",
                   *args

    lib.install buildpath.glob("install-python3/lib/*{python,numpy}*")
    (lib/"cmake").install buildpath.glob("install-python3/lib/cmake/*{python,numpy}*")

    # Fix the path to headers installed in `boost` formula
    cmake_configs = lib.glob("cmake/boost_{python,numpy}*/boost_{python,numpy}-config.cmake")
    inreplace cmake_configs, '(_BOOST_INCLUDEDIR "${_BOOST_CMAKEDIR}/../../include/" ABSOLUTE)',
                             "(_BOOST_INCLUDEDIR \"#{formula_opt_include("boost")}/\" ABSOLUTE)"
  end

  test do
    (testpath/"hello.cpp").write <<~CPP
      #include <boost/python.hpp>
      char const* greet() {
        return "Hello, world!";
      }
      BOOST_PYTHON_MODULE(hello)
      {
        boost::python::def("greet", greet);
      }
    CPP

    pyincludes = shell_output("#{python3}-config --includes").chomp.split
    pylib = shell_output("#{python3}-config --ldflags --embed").chomp.split
    pyver = Language::Python.major_minor_version(python3).to_s.delete(".")

    system ENV.cxx, "-shared", "-fPIC", "-std=c++17", "hello.cpp", "-L#{lib}", "-lboost_python#{pyver}",
                    "-o", "hello.so", *pyincludes, *pylib

    output = <<~PYTHON
      import hello
      print(hello.greet())
    PYTHON
    assert_match "Hello, world!", pipe_output(python3, output, 0)
  end
end
