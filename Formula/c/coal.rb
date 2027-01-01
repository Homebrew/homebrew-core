class Coal < Formula
  desc "Extension of the Flexible Collision Library"
  homepage "https://github.com/coal-library/coal"
  url "https://github.com/coal-library/coal/releases/download/v3.0.4/coal-3.0.4.tar.gz"
  sha256 "0a9091aa281f51b9513f11aae39758a6188bca63010524f36b3bdc566381ca4a"
  license "BSD-2-Clause"
  revision 4
  compatibility_version 2
  head "https://github.com/coal-library/coal.git", branch: "devel"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "08cc84dc3e8d81a399a94a14dbb5cdc0fe6ebfa09ce881e16a1c8f081015f091"
    sha256 cellar: :any, arm64_golden_gate: "69da27482b81aaac54e11aa910affd9c3ca41b6d610c3463161e8ff936469d92"
    sha256 cellar: :any, arm64_tahoe:       "b47c16a3673c34ab20d7aa0903d5392e4e7bf35623a71117e744ca67aeb0a45a"
    sha256 cellar: :any, arm64_sequoia:     "9cd5ec2a569978d75ca3af655a861f69add70e9ca7ea53fcafbd66613d1f942c"
    sha256 cellar: :any, arm64_linux:       "692b7edb2ffb820987e4eab841e26c689275f67e2d5b4cfa0c8c33f77486a1af"
    sha256 cellar: :any, x86_64_linux:      "7df5cd3a9711dfcba24a8638220750253b7e167da42098604255200850910811"
  end

  depends_on "cmake" => :build
  depends_on "doxygen" => :build
  depends_on "pkgconf" => :build
  depends_on "assimp"
  depends_on "boost"
  depends_on "boost-python3"
  depends_on "eigen"
  depends_on "eigenpy"
  depends_on "octomap"
  depends_on "python@3.15"

  deny_network_access!

  def install
    ENV.prepend_path "PYTHONPATH", formula_opt_prefix("eigenpy")/Language::Python.site_packages(python3)
    ENV.prepend_path "Eigen3_DIR", Formula["eigen"].opt_share/"eigen3/cmake"

    # FIXME: octomap 2 only accepts 2.0.x version requests, so drop the 1.8 minimum until coal supports octomap 2
    inreplace "CMakeLists.txt", "ADD_PROJECT_DEPENDENCY(octomap 1.8.0 ", "ADD_PROJECT_DEPENDENCY(octomap "

    # enable backward compatibility with hpp-fcl
    args = %W[
      -DPYTHON_EXECUTABLE=#{python3}
      -DCOAL_BACKWARD_COMPATIBILITY_WITH_HPP_FCL=ON
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    %w[hppfcl coal].each do |module_name|
      system python3, "-c", <<~PYTHON
        exec("""
        import #{module_name}
        radius = 0.5
        sphere = #{module_name}.Sphere(0.5)
        assert sphere.radius == radius
        """)
      PYTHON
    end
  end
end
