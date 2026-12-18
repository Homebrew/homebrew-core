class Nest < Formula
  desc "Neural Simulation Tool (NEST) with Python3 bindings (PyNEST)"
  homepage "https://www.nest-simulator.org/"
  url "https://github.com/nest/nest-simulator/archive/refs/tags/v3.11.tar.gz"
  sha256 "1124dd5cbbfb4c4523f73530131f66893d95a68321792ba2183de2d329bdcd61"
  license "GPL-2.0-or-later"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "6f78cc9b85e9619afdea75593dcc5f7316b8fd1d1b163ec8912d0a2071029c45"
    sha256               arm64_golden_gate: "e84c4339b7b5b68529626e58e9cf5b1dff03f7c5b1aa941a1089ea997bee9f06"
    sha256               arm64_tahoe:       "654fa910eb82d6e8e4a74f15f4bd8885d381f5ac5451c837fc865b3b0568d688"
    sha256               arm64_sequoia:     "957402bd9c99f99c347a1fedfb9929e4512fd45660a01ce64e96973f8dbe5817"
    sha256               arm64_linux:       "12297f19640628b5213407cdeea5780bd4643a4071ebdf404ea8c587cf61e3ff"
    sha256 cellar: :any, x86_64_linux:      "231867628b59294ee1b1002b3cf033c73e249bb0a072df6b30f8e7f231477b16"
  end

  depends_on "cmake" => :build
  depends_on "cython" => :build
  depends_on "gsl"
  depends_on "libtool"
  depends_on "numpy"
  depends_on "python@3.15"

  on_macos do
    depends_on "libomp"
  end

  deny_network_access!

  def install
    # Keep building without Boost and drop options newly rejected as unknown
    system "cmake", "-S", ".", "-B", "build", "-Dwith-boost=OFF",
                    *std_cmake_args.reject { |s| s["BUILD_TESTING"] || s["CCACHE_FOUND"] }
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # Replace internally accessible gcc with externally accessible version
    # in nest-config if required
    inreplace bin/"nest-config", Superenv.shims_path/ENV.cxx, ENV.cxx
  end

  def caveats
    <<~EOS
      The PyNEST bindings and its dependencies are installed with the python@#{Language::Python.major_minor_version python3} formula.
      If you want to use PyNEST, use the Python interpreter from this path:

          #{python3.dirname}

      You may want to add this to your PATH.
    EOS
  end

  test do
    system bin/"nest-config", "--version"

    # check whether NEST is importable form python
    system python3, "-c", "'import nest'"
  end
end
