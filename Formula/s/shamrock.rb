class Shamrock < Formula
  desc "Astrophysical hydrodynamics using SYCL"
  homepage "https://shamrock-code.github.io"
  license "CECILL-2.1"
  revision 2
  head "https://github.com/Shamrock-code/Shamrock.git", branch: "main"

  stable do
    url "https://github.com/Shamrock-code/Shamrock/releases/download/v2025.10.0/shamrock-2025.10.0.tar"
    sha256 "72683352d862d7b3d39568151a17ea78633bd4976a40eacb77098d3ef0ca3c55"

    # Backport fix for newer Clang
    patch do
      url "https://github.com/Shamrock-code/Shamrock/commit/32f3676a036f21d6b92048dde87a1b636929b0ed.patch?full_index=1"
      sha256 "75ab79466a190458b663e06fd101089fbea09b32031d2c61798857a33524dc62"
      type :backport
      resolves "https://github.com/Shamrock-code/Shamrock/pull/1783"
    end
  end

  bottle do
    manifest_sha256 "18286c9b00e1f2651542f691c687a7644bc8581fbfd474c98f15aebe8fc0fb69"
    sha256 arm64_golden_gate: "e2f81a1504ec912b0215664fe4b1105866480d839280e7049e98788f040921a9"
    sha256 arm64_tahoe:       "2a392d71b50329ea41f7b35b7b99b587dc55a7998f45220cfcb86a4b96e7db90"
    sha256 arm64_sequoia:     "2dea57db7df306f3d126f7a9adbe05812d4484aecfe29a1db2245ef4aec2a4a5"
    sha256 arm64_linux:       "7b9ee3ec165c146718f12068aac10e6fa993bc97859830211fd7f9f0d2e1961d"
    sha256 x86_64_linux:      "e2caf7d1db8f8b137ed0aff11786db14bac2229acc5118f6536e9ec27eaa73bb"
  end

  depends_on "cmake" => :build
  depends_on "fmt" => :build
  depends_on "nlohmann-json" => :build
  depends_on "pybind11" => :build
  depends_on "adaptivecpp"
  depends_on "open-mpi"
  depends_on "python@3.15"

  on_macos do
    depends_on "libomp"
  end

  allow_network_access! :test

  def install
    rm_r(%w[
      external/fmt
      external/nlohmann_json
      external/pybind11
    ])

    args = %W[
      -DSHAMROCK_ENABLE_BACKEND=SYCL
      -DPYTHON_EXECUTABLE=#{python3}
      -DCMAKE_INSTALL_PYTHONDIR=#{prefix}/#{Language::Python.site_packages(python3)}
      -DSYCL_IMPLEMENTATION=ACPPDirect
      -DCMAKE_CXX_COMPILER=acpp
      -DACPP_PATH=#{formula_opt_prefix("adaptivecpp")}
      -DSHAMROCK_EXTERNAL_FMTLIB=ON
      -DSHAMROCK_EXTERNAL_JSON=ON
      -DSHAMROCK_EXTERNAL_PYBIND11=ON
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"shamrock", "--help"
    system bin/"shamrock", "--smi"
    system "mpirun", "-n", "1", bin/"shamrock", "--smi"
    system python3, "-c", "import shamrock"
  end
end
