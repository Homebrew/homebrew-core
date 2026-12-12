class Sfcgal < Formula
  desc "C++ wrapper library around CGAL"
  homepage "https://sfcgal.gitlab.io/SFCGAL/"
  url "https://gitlab.com/sfcgal/SFCGAL/-/archive/v2.3.1/SFCGAL-v2.3.1.tar.gz"
  sha256 "b71cff531cf3a500e56e90d7102cb6c60c940952d7de9a5fbd6b813d16584389"
  license "LGPL-2.0-or-later"
  revision 1
  compatibility_version 1

  bottle do
    manifest_sha256 "2f691fd795714632c56e3435a8c14646d8fcc89c95ce8734dafb009fd8dc4f95"
    sha256 cellar: :any, arm64_golden_gate: "07c6e98fc3f88ecc7a5d3ca566d3a15c0a3a09a90903e02bc9cebf603d3eeaff"
    sha256 cellar: :any, arm64_tahoe:       "bffcf652d672f94ec23122eb279b8e7714a2d4be1c2871d785bac7544e8e3b32"
    sha256 cellar: :any, arm64_sequoia:     "4c8149263e76b819a0bac1e70830d8becc6a8edbba77cbe3f49937712ec75238"
    sha256 cellar: :any, arm64_linux:       "bf4a91b39d49e4a7361933f2f992fde65e911fd9e4e5c838b9a0e87fe51c8e28"
    sha256 cellar: :any, x86_64_linux:      "3f4aa9be158a4aa5a31e3332a290bb9b3b3a100025b504c27fb9429d1e16d813"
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
