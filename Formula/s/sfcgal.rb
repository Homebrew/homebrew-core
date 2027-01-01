class Sfcgal < Formula
  desc "C++ wrapper library around CGAL"
  homepage "https://sfcgal.gitlab.io/SFCGAL/"
  url "https://gitlab.com/sfcgal/SFCGAL/-/archive/v2.3.1/SFCGAL-v2.3.1.tar.gz"
  sha256 "b71cff531cf3a500e56e90d7102cb6c60c940952d7de9a5fbd6b813d16584389"
  license "LGPL-2.0-or-later"
  revision 1
  compatibility_version 1

  bottle do
    manifest_sha256 "fada0023b812e9e71d524d2be108779667d7d08014d6e8d688d08f130419b46e"
    sha256 cellar: :any, arm64_golden_gate: "48a33032eb4c6496022c84006b871f06e2fb854574c89acfc49f9c371b486440"
    sha256 cellar: :any, arm64_tahoe:       "689648c4d3b1498e7edd571aa2e64b42f87ab791a99de094b980dd359ea81fd2"
    sha256 cellar: :any, arm64_sequoia:     "4b152521344ed735ee4cd5259462324d21262fc06467af8fb8a1b6dde06ba1f8"
    sha256 cellar: :any, arm64_linux:       "1a83d546f17308c8d8b93c478def2cd7e72e48378fa5878cd69521df904be214"
    sha256 cellar: :any, x86_64_linux:      "a7fe5d71afa367f8062b981ccbdf9ad1756cd7cfae85cb48ba6f65842317cb86"
  end

  depends_on "cmake" => :build
  depends_on "eigen" => :build
  depends_on "nlohmann-json" => :build
  depends_on "boost"
  depends_on "cgal"
  depends_on "gmp"
  depends_on "mpfr"

  deny_network_access!

  def install
    # TODO: Drop SFCGAL_WITH_EIGEN=ON once SFCGAL enbles it when Eigen is detected
    # See: https://gitlab.com/sfcgal/SFCGAL/-/merge_requests/778
    system "cmake", "-S", ".", "-B", "build", "-DSFCGAL_WITH_EIGEN=ON", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    assert_equal prefix.to_s, shell_output("#{bin}/sfcgal-config --prefix").strip
  end
end
