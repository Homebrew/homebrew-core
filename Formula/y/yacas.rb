class Yacas < Formula
  desc "General purpose computer algebra system"
  homepage "https://www.yacas.org/"
  url "https://github.com/grzegorzmazur/yacas/archive/refs/tags/v26.12.0.tar.gz"
  sha256 "d96bd30c73ed6dae222adc436714db85da69d1fb032db4d24d29a99469c407f6"
  license "LGPL-2.1-or-later"

  bottle do
    manifest_sha256 "5618d58000e374dfdb6e27a4ddbd7b50c22d877c081220ca67afc5eda006dfe1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b8f20f3632ce0592a6bc875fc016c8666cf8f3da31fbe16bc69cb6a099d07f43"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6925c0584a293e0534410f1c7061d52c7dfb76046956d4cbf4e62151db807de0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "88bf09469aac1f761174e268482b4c823e557f7afa1bee8cc516ebe027d0476e"
    sha256 cellar: :any,                 arm64_linux:       "17e849c0482024e5622e3042b74c5dbb98de1539d1454e2305e7a2515d077c98"
    sha256 cellar: :any,                 x86_64_linux:      "53297b8c8fd3dcc1002625f151b8c7640539800a5e32353a554537c5348700b5"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    cmake_args = [
      "-DENABLE_CYACAS_GUI=OFF",
      "-DENABLE_CYACAS_KERNEL=OFF",
      "-DCMAKE_C_COMPILER=#{ENV.cc}",
      "-DCMAKE_CXX_COMPILER=#{ENV.cxx}",
    ]
    system "cmake", "-S", ".", "-B", "build", *cmake_args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    pkgshare.install "scripts"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/yacas -v")
  end
end
