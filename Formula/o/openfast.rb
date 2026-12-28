class Openfast < Formula
  desc "NREL-supported OpenFAST whole-turbine simulation code"
  homepage "https://openfast.readthedocs.io"
  url "https://github.com/openfast/openfast.git",
      tag:      "v5.0.1",
      revision: "190ed7ec464f341c7a66861480610b356e96aa9f"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "4fb00aa93cf05c6a0db8f285d00c9affdca33db4bada6fdd946a69e1282279f1"
    sha256 cellar: :any, arm64_golden_gate: "4f9705889261ec62f65e1d2503b2e849e1d78bc114e06a129f3940e8154dd3ac"
    sha256 cellar: :any, arm64_tahoe:       "4d965758468b2f397a7a7daf792f2ee5cd043a8fc52ac79ec766dd972a752b14"
    sha256 cellar: :any, arm64_sequoia:     "adf19af817a6dd35c000d3771769ed3a87abadeb6f38c3c837a6b940dbbc855a"
    sha256 cellar: :any, arm64_linux:       "76c2e170f93c2e5ec7475104b13a712bd54b7878b4664b21de3ea829db74ee99"
    sha256 cellar: :any, x86_64_linux:      "a282dd9cbd4fdd051eeb956f720729884d76f6214ef8f62c8bbc48375f1800ff"
  end

  depends_on "cmake" => :build
  depends_on "gcc" # for gfortran
  depends_on "openblas"

  deny_network_access!

  def install
    args = %w[
      -DDOUBLE_PRECISION=OFF
      -DBLA_VENDOR=OpenBLAS
    ]

    system "cmake", "-S", ".", "-B", ".", *args, *std_cmake_args
    system "cmake", "--build", ".", "--target", "openfast"
    bin.install "glue-codes/openfast/openfast"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/openfast -h")
  end
end
